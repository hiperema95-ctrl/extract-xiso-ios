#include "XISOBridge.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>
#include <ctype.h>
#include <dirent.h>
#include <sys/stat.h>
#include <errno.h>

#define XDVDFS_SECTOR_SIZE 2048ULL
#define XDVDFS_VD_SECTOR 32ULL
#define XDVDFS_VD_OFFSET (XDVDFS_VD_SECTOR * XDVDFS_SECTOR_SIZE)
#define XDVDFS_MAGIC "MICROSOFT*XBOX*MEDIA"
#define XDVDFS_ATTR_DIR 0x10

#define SVOD_HASH_SIZE 4096ULL
#define SVOD_BLOCKS_PER_L0 204ULL
#define SVOD_L0_DATA_SIZE (SVOD_BLOCKS_PER_L0 * 4096ULL)      /* 0xCC000 = 835,584 bytes */
#define SVOD_SUBBLOCK_SIZE (SVOD_HASH_SIZE + SVOD_L0_DATA_SIZE) /* 0xCD000 = 839,680 bytes */
#define SVOD_MAX_CHUNKS 1024

static volatile int g_xiso_cancel_flag = 0;

void xiso_cancel_active_task(void) {
    g_xiso_cancel_flag = 1;
}

void xiso_reset_cancel_flag(void) {
    g_xiso_cancel_flag = 0;
}

static uint16_t god_read_le16(const uint8_t *p) {
    return (uint16_t)p[0] | ((uint16_t)p[1] << 8);
}

static uint32_t god_read_le32(const uint8_t *p) {
    return (uint32_t)p[0] | ((uint32_t)p[1] << 8) | ((uint32_t)p[2] << 16) | ((uint32_t)p[3] << 24);
}

static uint32_t god_read_be32(const uint8_t *p) {
    return ((uint32_t)p[0] << 24) | ((uint32_t)p[1] << 16) | ((uint32_t)p[2] << 8) | (uint32_t)p[3];
}

static void god_write_le32(uint8_t *p, uint32_t v) {
    p[0] = (uint8_t)(v & 0xFF);
    p[1] = (uint8_t)((v >> 8) & 0xFF);
    p[2] = (uint8_t)((v >> 16) & 0xFF);
    p[3] = (uint8_t)((v >> 24) & 0xFF);
}

static bool god_verify_vd_sector(const uint8_t *sec) {
    return memcmp(sec, XDVDFS_MAGIC, 20) == 0 && memcmp(sec + 0x7EC, XDVDFS_MAGIC, 20) == 0;
}

static bool god_find_chunk_path(const char *data_dir, uint32_t index, char *out_path, size_t out_size) {
    struct stat st;
    snprintf(out_path, out_size, "%s/Data%04u", data_dir, index);
    if (stat(out_path, &st) == 0 && S_ISREG(st.st_mode)) return true;
    snprintf(out_path, out_size, "%s/data%04u", data_dir, index);
    if (stat(out_path, &st) == 0 && S_ISREG(st.st_mode)) return true;
    snprintf(out_path, out_size, "%s/DATA%04u", data_dir, index);
    if (stat(out_path, &st) == 0 && S_ISREG(st.st_mode)) return true;
    return false;
}

/* ============================================================================
 * 1. SVOD Header (0xB000 bytes, offset 0x379) Discovery & Descriptor Parser
 * ============================================================================ */

typedef struct {
    bool has_header;
    bool enhanced_gdf_layout;
    uint8_t features_byte;
    uint32_t data_block_count;   /* 24-bit LE at 0x392 */
    uint32_t start_data_block;   /* 24-bit LE at 0x395 (primary) */
    uint32_t start_data_block_be;/* 24-bit BE at 0x395 (alternate) */
    char header_path[1024];
} svod_header_info_t;

static bool read_svod_header_file(const char *path, svod_header_info_t *out) {
    FILE *fp = fopen(path, "rb");
    if (!fp) return false;
    uint8_t hdr[0x400];
    size_t r = fread(hdr, 1, sizeof(hdr), fp);
    fclose(fp);
    if (r < 0x39D) return false;
    if (memcmp(hdr, "LIVE", 4) != 0 && memcmp(hdr, "PIRS", 4) != 0 && memcmp(hdr, "CON ", 4) != 0) {
        return false;
    }

    uint8_t desc_size = hdr[0x379];
    uint8_t features = hdr[0x391];
    uint32_t block_count = (uint32_t)hdr[0x392] | ((uint32_t)hdr[0x393] << 8) | ((uint32_t)hdr[0x394] << 16);
    uint32_t start_block_le = (uint32_t)hdr[0x395] | ((uint32_t)hdr[0x396] << 8) | ((uint32_t)hdr[0x397] << 16);
    uint32_t start_block_be = ((uint32_t)hdr[0x395] << 16) | ((uint32_t)hdr[0x396] << 8) | (uint32_t)hdr[0x397];
    uint32_t vol_type = (r >= 0x3AD) ? god_read_be32(hdr + 0x3A9) : 0;

    if (desc_size != 0x24 && vol_type != 1) {
        return false;
    }

    out->has_header = true;
    out->features_byte = features;
    out->enhanced_gdf_layout = (features & 0x40) != 0;
    out->data_block_count = block_count;
    out->start_data_block = start_block_le;
    out->start_data_block_be = start_block_be;
    snprintf(out->header_path, sizeof(out->header_path), "%s", path);
    return true;
}

static void discover_svod_header_for_data_dir(const char *data_dir_path, svod_header_info_t *out) {
    memset(out, 0, sizeof(*out));

    /* 1. Direct sibling "<name>" when data_dir_path ends with ".data" */
    size_t dlen = strlen(data_dir_path);
    if (dlen > 5 && strcasecmp(data_dir_path + dlen - 5, ".data") == 0) {
        char sibling[1024];
        size_t copy_len = dlen - 5;
        if (copy_len >= sizeof(sibling)) copy_len = sizeof(sibling) - 1;
        memcpy(sibling, data_dir_path, copy_len);
        sibling[copy_len] = '\0';
        if (read_svod_header_file(sibling, out)) {
            return;
        }
    }

    /* 2. Fallback: look in parent directory for a ~0xB000-byte SVOD header file */
    char parent[1024];
    snprintf(parent, sizeof(parent), "%s", data_dir_path);
    while (strlen(parent) > 1 && parent[strlen(parent) - 1] == '/') {
        parent[strlen(parent) - 1] = '\0';
    }
    char *slash = strrchr(parent, '/');
    if (!slash) return;
    if (slash == parent) parent[1] = '\0';
    else *slash = '\0';

    DIR *dp = opendir(parent);
    if (!dp) return;
    struct dirent *de;
    while ((de = readdir(dp)) != NULL) {
        if (de->d_name[0] == '.') continue;
        char cand[1280];
        snprintf(cand, sizeof(cand), "%s/%s", parent, de->d_name);
        struct stat st;
        if (stat(cand, &st) == 0 && S_ISREG(st.st_mode) && st.st_size >= 0xA000 && st.st_size <= 0x20000) {
            if (read_svod_header_file(cand, out)) {
                break;
            }
        }
    }
    closedir(dp);
}

/* ============================================================================
 * 2. Zero-Copy Random-Access Hash-Stripped SVOD Clean Stream
 * ============================================================================ */

typedef struct {
    char data_dir[1024];
    uint32_t chunk_count;
    uint64_t chunk_raw_size[SVOD_MAX_CHUNKS];
    uint64_t chunk_clean_start[SVOD_MAX_CHUNKS];
    uint64_t chunk_clean_size[SVOD_MAX_CHUNKS];
    uint64_t total_clean_bytes;
    FILE *cached_fp;
    int32_t cached_chunk;
} svod_stream_t;

static uint64_t svod_compute_clean_size(uint64_t raw_size) {
    if (raw_size <= SVOD_HASH_SIZE) return 0;
    uint64_t rem = raw_size - SVOD_HASH_SIZE; /* Skip L1 Hash Table (0x1000) */
    uint64_t full_blocks = rem / SVOD_SUBBLOCK_SIZE;
    uint64_t tail = rem % SVOD_SUBBLOCK_SIZE;
    uint64_t clean = full_blocks * SVOD_L0_DATA_SIZE;
    if (tail > SVOD_HASH_SIZE) {
        clean += (tail - SVOD_HASH_SIZE);
    }
    return clean;
}

static int svod_stream_init(svod_stream_t *st, const char *data_dir_path) {
    memset(st, 0, sizeof(*st));
    snprintf(st->data_dir, sizeof(st->data_dir), "%s", data_dir_path);
    st->cached_chunk = -1;

    uint64_t clean_cursor = 0;
    char cpath[1200];
    while (st->chunk_count < SVOD_MAX_CHUNKS && god_find_chunk_path(data_dir_path, st->chunk_count, cpath, sizeof(cpath))) {
        struct stat fst;
        if (stat(cpath, &fst) != 0 || !S_ISREG(fst.st_mode)) break;
        uint64_t rsz = (uint64_t)fst.st_size;
        uint64_t csz = svod_compute_clean_size(rsz);
        st->chunk_raw_size[st->chunk_count] = rsz;
        st->chunk_clean_start[st->chunk_count] = clean_cursor;
        st->chunk_clean_size[st->chunk_count] = csz;
        clean_cursor += csz;
        st->chunk_count++;
    }
    st->total_clean_bytes = clean_cursor;
    return st->chunk_count > 0 ? 0 : -1;
}

static void svod_stream_close(svod_stream_t *st) {
    if (st->cached_fp) {
        fclose(st->cached_fp);
        st->cached_fp = NULL;
    }
    st->cached_chunk = -1;
}

static size_t svod_stream_read(svod_stream_t *st, uint64_t stream_off, uint8_t *out, size_t len) {
    if (stream_off >= st->total_clean_bytes || len == 0) return 0;
    if (len > st->total_clean_bytes - stream_off) {
        len = (size_t)(st->total_clean_bytes - stream_off);
    }

    size_t total_read = 0;
    while (total_read < len) {
        uint64_t cur = stream_off + total_read;
        uint32_t lo = 0, hi = st->chunk_count;
        while (lo + 1 < hi) {
            uint32_t mid = lo + (hi - lo) / 2;
            if (st->chunk_clean_start[mid] <= cur) lo = mid;
            else hi = mid;
        }
        uint32_t c = lo;
        uint64_t in_chunk = cur - st->chunk_clean_start[c];
        if (in_chunk >= st->chunk_clean_size[c]) break;

        if (st->cached_chunk != (int32_t)c) {
            if (st->cached_fp) {
                fclose(st->cached_fp);
                st->cached_fp = NULL;
            }
            char cpath[1200];
            if (!god_find_chunk_path(st->data_dir, c, cpath, sizeof(cpath))) break;
            st->cached_fp = fopen(cpath, "rb");
            if (!st->cached_fp) {
                st->cached_chunk = -1;
                break;
            }
            st->cached_chunk = (int32_t)c;
        }

        uint64_t l0_idx = in_chunk / SVOD_L0_DATA_SIZE;
        uint64_t l0_off = in_chunk % SVOD_L0_DATA_SIZE;
        uint64_t raw_off = SVOD_HASH_SIZE + l0_idx * SVOD_SUBBLOCK_SIZE + SVOD_HASH_SIZE + l0_off;

        uint64_t avail_l0 = SVOD_L0_DATA_SIZE - l0_off;
        uint64_t avail_chunk = st->chunk_clean_size[c] - in_chunk;
        uint64_t step = (uint64_t)(len - total_read);
        if (step > avail_l0) step = avail_l0;
        if (step > avail_chunk) step = avail_chunk;

        if (fseeko(st->cached_fp, (off_t)raw_off, SEEK_SET) != 0) break;
        size_t r = fread(out + total_read, 1, (size_t)step, st->cached_fp);
        if (r == 0) break;
        total_read += r;
    }
    return total_read;
}

/* ============================================================================
 * 3. XDVDFS Volume Descriptor & Self-Verifying Sector Shift Detector
 * ============================================================================ */

static bool svod_probe_vd(
    svod_stream_t *st,
    uint64_t *out_vd_off,
    uint8_t out_vd_sector[XDVDFS_SECTOR_SIZE]
) {
    uint8_t *buf = (uint8_t *)malloc(SVOD_L0_DATA_SIZE);
    if (!buf) return false;

    uint64_t max_scan = st->total_clean_bytes < (512ULL * 1024ULL * 1024ULL)
        ? st->total_clean_bytes : (512ULL * 1024ULL * 1024ULL);
    uint64_t pos = 0;

    while (pos < max_scan) {
        size_t to_read = (max_scan - pos) < SVOD_L0_DATA_SIZE
            ? (size_t)(max_scan - pos) : (size_t)SVOD_L0_DATA_SIZE;
        size_t r = svod_stream_read(st, pos, buf, to_read);
        if (r < XDVDFS_SECTOR_SIZE) break;

        for (size_t off = 0; off + XDVDFS_SECTOR_SIZE <= r; off += XDVDFS_SECTOR_SIZE) {
            if (buf[off] == 'M' && buf[off + 1] == 'I' && god_verify_vd_sector(buf + off)) {
                *out_vd_off = pos + off;
                memcpy(out_vd_sector, buf + off, XDVDFS_SECTOR_SIZE);
                free(buf);
                return true;
            }
        }
        pos += r;
    }

    free(buf);
    return false;
}

static int validate_gdfx_dir_buffer(
    svod_stream_t *st,
    const uint8_t *dir_buf,
    uint32_t dir_size,
    int64_t gdf_to_stream_delta,
    bool verify_children_payloads,
    uint32_t *out_entry_count
) {
    if (!dir_buf || dir_size < 16 || dir_size > 16 * 1024 * 1024) return 0;

    uint32_t max_words = dir_size / 4;
    uint8_t *visited = (uint8_t *)calloc((max_words + 7) / 8 + 1, 1);
    uint32_t *stack = (uint32_t *)malloc(4096 * sizeof(uint32_t));
    if (!visited || !stack) {
        free(visited);
        free(stack);
        return 0;
    }

    uint64_t total_clean_sectors = st->total_clean_bytes / XDVDFS_SECTOR_SIZE;
    int sp = 0;
    stack[sp++] = 0;
    uint32_t entries = 0;
    int bonus = 0;
    bool invalid = false;

    while (sp > 0 && entries < 8192) {
        uint32_t off = stack[--sp];
        if (off + 14 > dir_size) { invalid = true; break; }
        uint32_t word_idx = off / 4;
        if (visited[word_idx >> 3] & (1U << (word_idx & 7))) continue;
        visited[word_idx >> 3] |= (uint8_t)(1U << (word_idx & 7));

        uint16_t left_w = god_read_le16(dir_buf + off);
        uint16_t right_w = god_read_le16(dir_buf + off + 2);
        uint32_t start_sec = god_read_le32(dir_buf + off + 4);
        uint32_t fsize = god_read_le32(dir_buf + off + 8);
        uint8_t attr = dir_buf[off + 12];
        uint8_t nlen = dir_buf[off + 13];

        if (nlen == 0 || off + 14 + nlen > dir_size) { invalid = true; break; }
        for (uint8_t i = 0; i < nlen; i++) {
            uint8_t ch = dir_buf[off + 14 + i];
            if (ch < 0x20 || ch > 0x7E || ch == '/' || ch == '\\') {
                invalid = true;
                break;
            }
        }
        if (invalid) break;

        if (fsize > 0) {
            int64_t mapped_sec = (int64_t)start_sec + gdf_to_stream_delta;
            uint64_t need_secs = ((uint64_t)fsize + XDVDFS_SECTOR_SIZE - 1) / XDVDFS_SECTOR_SIZE;
            if (mapped_sec < 0 || (uint64_t)mapped_sec + need_secs > total_clean_sectors + 16) {
                invalid = true;
                break;
            }
        }

        entries++;

        if (verify_children_payloads) {
            char name[256];
            memcpy(name, dir_buf + off + 14, nlen);
            name[nlen] = '\0';

            if (!(attr & XDVDFS_ATTR_DIR) && fsize >= 4) {
                if (strcasecmp(name, "default.xex") == 0) {
                    int64_t mapped_sec = (int64_t)start_sec + gdf_to_stream_delta;
                    uint8_t magic4[4] = {0};
                    if (mapped_sec >= 0 && svod_stream_read(st, (uint64_t)mapped_sec * XDVDFS_SECTOR_SIZE, magic4, 4) == 4) {
                        if (memcmp(magic4, "XEX2", 4) == 0 || memcmp(magic4, "XEX1", 4) == 0) {
                            bonus += 1000;
                        } else {
                            invalid = true;
                            break;
                        }
                    }
                } else if (strcasecmp(name, "default.xbe") == 0) {
                    int64_t mapped_sec = (int64_t)start_sec + gdf_to_stream_delta;
                    uint8_t magic4[4] = {0};
                    if (mapped_sec >= 0 && svod_stream_read(st, (uint64_t)mapped_sec * XDVDFS_SECTOR_SIZE, magic4, 4) == 4) {
                        if (memcmp(magic4, "XBEH", 4) == 0) {
                            bonus += 1000;
                        } else {
                            invalid = true;
                            break;
                        }
                    }
                }
            } else if ((attr & XDVDFS_ATTR_DIR) && fsize >= 16 && fsize <= 256 * 1024 && bonus < 1000) {
                int64_t sub_sec = (int64_t)start_sec + gdf_to_stream_delta;
                if (sub_sec >= 0) {
                    uint8_t *sub_buf = (uint8_t *)malloc(fsize);
                    if (sub_buf) {
                        if (svod_stream_read(st, (uint64_t)sub_sec * XDVDFS_SECTOR_SIZE, sub_buf, fsize) == fsize) {
                            uint32_t sub_cnt = 0;
                            if (validate_gdfx_dir_buffer(st, sub_buf, fsize, gdf_to_stream_delta, false, &sub_cnt) > 0 && sub_cnt > 0) {
                                bonus += 400;
                            } else {
                                invalid = true;
                            }
                        }
                        free(sub_buf);
                        if (invalid) break;
                    }
                }
            }
        }

        if (left_w != 0 && left_w != 0xFFFF) {
            uint32_t loff = (uint32_t)left_w * 4;
            if (loff + 14 > dir_size) { invalid = true; break; }
            if (sp < 4096) stack[sp++] = loff;
        }
        if (right_w != 0 && right_w != 0xFFFF) {
            uint32_t roff = (uint32_t)right_w * 4;
            if (roff + 14 > dir_size) { invalid = true; break; }
            if (sp < 4096) stack[sp++] = roff;
        }
    }

    free(visited);
    free(stack);

    if (invalid || entries == 0) return 0;
    if (out_entry_count) *out_entry_count = entries;
    return 100 + bonus + (int)(entries < 100 ? entries : 100);
}

static int score_gdf_to_stream_delta(
    svod_stream_t *st,
    uint32_t root_dir_sector,
    uint32_t root_dir_size,
    int64_t delta
) {
    if (root_dir_size == 0 || root_dir_size > 4 * 1024 * 1024) return 0;
    int64_t root_stream_sec = (int64_t)root_dir_sector + delta;
    if (root_stream_sec < 0) return 0;
    uint64_t root_off = (uint64_t)root_stream_sec * XDVDFS_SECTOR_SIZE;
    if (root_off + root_dir_size > st->total_clean_bytes) return 0;

    uint8_t *buf = (uint8_t *)malloc(root_dir_size);
    if (!buf) return 0;
    if (svod_stream_read(st, root_off, buf, root_dir_size) != root_dir_size) {
        free(buf);
        return 0;
    }
    int score = validate_gdfx_dir_buffer(st, buf, root_dir_size, delta, true, NULL);
    free(buf);
    return score;
}

static bool detect_best_gdf_to_stream_delta(
    svod_stream_t *st,
    const svod_header_info_t *hdr,
    uint64_t vd_stream_sec,
    uint32_t root_dir_sector,
    uint32_t root_dir_size,
    int64_t *out_delta
) {
    int64_t candidates[64];
    int ncand = 0;

#define ADD_CAND(v) do { \
    int64_t _v = (v); \
    bool _dup = false; \
    for (int _k = 0; _k < ncand; _k++) { if (candidates[_k] == _v) { _dup = true; break; } } \
    if (!_dup && ncand < 64) candidates[ncand++] = _v; \
} while (0)

    /* 1. Standard VD-relative & EGDF shifts (+0, +2, -2, +1, -1, +4, -4) */
    int64_t base_d = (int64_t)vd_stream_sec - 32;
    ADD_CAND(base_d);
    ADD_CAND(base_d + 2);
    ADD_CAND(base_d - 2);
    ADD_CAND(base_d + 1);
    ADD_CAND(base_d - 1);
    ADD_CAND(base_d + 4);
    ADD_CAND(base_d - 4);

    /* 2. SVOD header start_data_block derived shifts (both LE and BE, 4KB SVOD blocks & 2KB sectors) */
    if (hdr->has_header) {
        uint32_t sbs[2] = { hdr->start_data_block, hdr->start_data_block_be };
        for (int sbi = 0; sbi < 2; sbi++) {
            if (sbs[sbi] == 0) continue;
            int64_t sb = (int64_t)sbs[sbi];
            ADD_CAND(-sb * 2);
            ADD_CAND(-sb * 2 + 2);
            ADD_CAND(-sb * 2 - 2);
            ADD_CAND(-sb * 2 + 32);
            ADD_CAND(-sb * 2 + (int64_t)vd_stream_sec);
            ADD_CAND(-sb);
            ADD_CAND(-sb + 2);
            ADD_CAND(-sb - 2);
            ADD_CAND(-sb + 32);
            ADD_CAND(-sb + (int64_t)vd_stream_sec);
        }
    }

    /* 3. Common raburton/god2iso & Xbox 360 partition shifts */
    ADD_CAND(-0x2000);
    ADD_CAND(-0x1000);
    ADD_CAND(-0x2000 + (int64_t)vd_stream_sec);
    ADD_CAND(-0x1000 + (int64_t)vd_stream_sec);
    ADD_CAND((int64_t)vd_stream_sec + 1 - (int64_t)root_dir_sector);
    ADD_CAND((int64_t)vd_stream_sec + 2 - (int64_t)root_dir_sector);
    ADD_CAND(0);

#undef ADD_CAND

    int best_score = 0;
    int64_t best_delta = base_d;

    for (int i = 0; i < ncand; i++) {
        int sc = score_gdf_to_stream_delta(st, root_dir_sector, root_dir_size, candidates[i]);
        if (sc > best_score) {
            best_score = sc;
            best_delta = candidates[i];
            if (sc >= 1100) break; /* Verified default.xex (XEX2) / default.xbe (XBEH) */
        }
    }

    if (best_score > 0) {
        *out_delta = best_delta;
        return true;
    }

    /* 4. Fallback bounded scan of first 32 MB for root directory containing default.xex / default.xbe / $SystemUpdate */
    uint64_t scan_limit = st->total_clean_bytes < (32ULL * 1024ULL * 1024ULL)
        ? st->total_clean_bytes : (32ULL * 1024ULL * 1024ULL);
    uint8_t *chunk = (uint8_t *)malloc(SVOD_L0_DATA_SIZE);
    if (chunk) {
        uint64_t pos = 0;
        while (pos < scan_limit && best_score == 0) {
            size_t to_read = (scan_limit - pos) < SVOD_L0_DATA_SIZE
                ? (size_t)(scan_limit - pos) : (size_t)SVOD_L0_DATA_SIZE;
            size_t r = svod_stream_read(st, pos, chunk, to_read);
            if (r < XDVDFS_SECTOR_SIZE) break;
            for (size_t off = 0; off + XDVDFS_SECTOR_SIZE <= r; off += XDVDFS_SECTOR_SIZE) {
                const uint8_t *sec = chunk + off;
                bool hint = false;
                for (size_t k = 14; k + 11 <= XDVDFS_SECTOR_SIZE; k++) {
                    if ((sec[k] == 'd' || sec[k] == 'D') &&
                        sec[k + 7] == '.' &&
                        (sec[k + 8] == 'x' || sec[k + 8] == 'X') &&
                        (sec[k + 9] == 'e' || sec[k + 9] == 'E' || sec[k + 9] == 'b' || sec[k + 9] == 'B')) {
                        hint = true;
                        break;
                    }
                    if (sec[k] == '$' && k + 13 <= XDVDFS_SECTOR_SIZE && memcmp(sec + k, "$SystemUpdate", 13) == 0) {
                        hint = true;
                        break;
                    }
                }
                if (!hint) continue;

                uint64_t cand_root_sec = (pos + off) / XDVDFS_SECTOR_SIZE;
                int64_t cand_delta = (int64_t)cand_root_sec - (int64_t)root_dir_sector;
                int sc = score_gdf_to_stream_delta(st, root_dir_sector, root_dir_size, cand_delta);
                if (sc > best_score) {
                    best_score = sc;
                    best_delta = cand_delta;
                    if (sc >= 1100) break;
                }
            }
            pos += r;
        }
        free(chunk);
    }

    *out_delta = best_delta;
    return best_score > 0;
}

/* ============================================================================
 * 4. Full GDFX Tree Bounds Scanner & Recursive Multi-Sector In-Place Rebaser
 * ============================================================================ */

typedef struct {
    uint32_t sector;
    uint32_t size;
} gdfx_dir_job_t;

static bool sector_in_visited_list(const uint32_t *list, uint32_t count, uint32_t sec) {
    for (uint32_t i = 0; i < count; i++) {
        if (list[i] == sec) return true;
    }
    return false;
}

static uint64_t find_min_referenced_stream_sector(
    svod_stream_t *st,
    uint32_t root_dir_sector,
    uint32_t root_dir_size,
    int64_t gdf_to_stream_delta,
    uint64_t fallback_min_sec
) {
    int64_t root_s = (int64_t)root_dir_sector + gdf_to_stream_delta;
    if (root_s < 0) return fallback_min_sec;

    uint64_t min_sec = (uint64_t)root_s;

    uint32_t q_cap = 256, q_head = 0, q_tail = 0;
    gdfx_dir_job_t *queue = (gdfx_dir_job_t *)malloc(q_cap * sizeof(gdfx_dir_job_t));
    uint32_t v_cap = 256, v_count = 0;
    uint32_t *visited_secs = (uint32_t *)malloc(v_cap * sizeof(uint32_t));
    if (!queue || !visited_secs) {
        free(queue);
        free(visited_secs);
        return min_sec;
    }

    queue[q_tail++] = (gdfx_dir_job_t){ root_dir_sector, root_dir_size };
    visited_secs[v_count++] = root_dir_sector;

    while (q_head < q_tail && v_count < 32768) {
        gdfx_dir_job_t job = queue[q_head++];
        if (job.size == 0 || job.size > 4 * 1024 * 1024) continue;
        int64_t s_sec = (int64_t)job.sector + gdf_to_stream_delta;
        if (s_sec < 0) continue;
        if ((uint64_t)s_sec < min_sec) min_sec = (uint64_t)s_sec;

        uint8_t *buf = (uint8_t *)malloc(job.size);
        if (!buf) continue;
        if (svod_stream_read(st, (uint64_t)s_sec * XDVDFS_SECTOR_SIZE, buf, job.size) != job.size) {
            free(buf);
            continue;
        }

        uint32_t max_words = job.size / 4;
        uint8_t *wvis = (uint8_t *)calloc((max_words + 7) / 8 + 1, 1);
        uint32_t *stk = (uint32_t *)malloc(4096 * sizeof(uint32_t));
        if (wvis && stk) {
            int sp = 0;
            stk[sp++] = 0;
            while (sp > 0) {
                uint32_t off = stk[--sp];
                if (off + 14 > job.size) continue;
                uint32_t widx = off / 4;
                if (wvis[widx >> 3] & (1U << (widx & 7))) continue;
                wvis[widx >> 3] |= (uint8_t)(1U << (widx & 7));

                uint16_t left_w = god_read_le16(buf + off);
                uint16_t right_w = god_read_le16(buf + off + 2);
                uint32_t entry_sec = god_read_le32(buf + off + 4);
                uint32_t entry_sz = god_read_le32(buf + off + 8);
                uint8_t attr = buf[off + 12];

                if (entry_sz > 0) {
                    int64_t es = (int64_t)entry_sec + gdf_to_stream_delta;
                    if (es >= 0 && (uint64_t)es < min_sec) {
                        min_sec = (uint64_t)es;
                    }
                    if ((attr & XDVDFS_ATTR_DIR) && !sector_in_visited_list(visited_secs, v_count, entry_sec)) {
                        if (v_count >= v_cap) {
                            v_cap *= 2;
                            uint32_t *nv = (uint32_t *)realloc(visited_secs, v_cap * sizeof(uint32_t));
                            if (nv) visited_secs = nv;
                        }
                        if (q_tail >= q_cap) {
                            q_cap *= 2;
                            gdfx_dir_job_t *nq = (gdfx_dir_job_t *)realloc(queue, q_cap * sizeof(gdfx_dir_job_t));
                            if (nq) queue = nq;
                        }
                        if (v_count < v_cap && q_tail < q_cap) {
                            visited_secs[v_count++] = entry_sec;
                            queue[q_tail++] = (gdfx_dir_job_t){ entry_sec, entry_sz };
                        }
                    }
                }

                if (left_w != 0 && left_w != 0xFFFF && (uint32_t)left_w * 4 + 14 <= job.size && sp < 4096) {
                    stk[sp++] = (uint32_t)left_w * 4;
                }
                if (right_w != 0 && right_w != 0xFFFF && (uint32_t)right_w * 4 + 14 <= job.size && sp < 4096) {
                    stk[sp++] = (uint32_t)right_w * 4;
                }
            }
        }
        free(wvis);
        free(stk);
        free(buf);
    }

    free(queue);
    free(visited_secs);
    return min_sec;
}

static int rebase_gdfx_directories_in_place(
    FILE *dest_fp,
    uint32_t root_dir_sector_rebased,
    uint32_t root_dir_size,
    int64_t sector_delta,
    uint32_t *out_rebased_dirs,
    uint32_t *out_rebased_entries
) {
    if (sector_delta == 0 || root_dir_size == 0) return 0;

    uint32_t q_cap = 256, q_head = 0, q_tail = 0;
    gdfx_dir_job_t *queue = (gdfx_dir_job_t *)malloc(q_cap * sizeof(gdfx_dir_job_t));
    uint32_t v_cap = 256, v_count = 0;
    uint32_t *visited_secs = (uint32_t *)malloc(v_cap * sizeof(uint32_t));
    if (!queue || !visited_secs) {
        free(queue);
        free(visited_secs);
        return -1;
    }

    queue[q_tail++] = (gdfx_dir_job_t){ root_dir_sector_rebased, root_dir_size };
    visited_secs[v_count++] = root_dir_sector_rebased;

    uint32_t dirs_done = 0;
    uint32_t entries_done = 0;
    int rc = 0;

    while (q_head < q_tail && v_count < 65536) {
        gdfx_dir_job_t job = queue[q_head++];
        if (job.size == 0 || job.size > 8 * 1024 * 1024) continue;

        uint8_t *buf = (uint8_t *)malloc(job.size);
        if (!buf) { rc = -2; break; }

        uint64_t file_off = (uint64_t)job.sector * XDVDFS_SECTOR_SIZE;
        if (fseeko(dest_fp, (off_t)file_off, SEEK_SET) != 0 ||
            fread(buf, 1, job.size, dest_fp) != job.size) {
            free(buf);
            rc = -3;
            break;
        }

        uint32_t max_words = job.size / 4;
        uint8_t *wvis = (uint8_t *)calloc((max_words + 7) / 8 + 1, 1);
        uint32_t *stk = (uint32_t *)malloc(8192 * sizeof(uint32_t));
        if (!wvis || !stk) {
            free(wvis);
            free(stk);
            free(buf);
            rc = -4;
            break;
        }

        int sp = 0;
        stk[sp++] = 0;
        while (sp > 0) {
            uint32_t off = stk[--sp];
            if (off + 14 > job.size) continue;
            uint32_t widx = off / 4;
            if (wvis[widx >> 3] & (1U << (widx & 7))) continue;
            wvis[widx >> 3] |= (uint8_t)(1U << (widx & 7));

            uint16_t left_w = god_read_le16(buf + off);
            uint16_t right_w = god_read_le16(buf + off + 2);
            uint32_t old_sec = god_read_le32(buf + off + 4);
            uint32_t entry_sz = god_read_le32(buf + off + 8);
            uint8_t attr = buf[off + 12];

            if (entry_sz > 0) {
                int64_t new_sec_i64 = (int64_t)old_sec + sector_delta;
                if (new_sec_i64 < 0) {
                    rc = -5;
                    break;
                }
                uint32_t new_sec = (uint32_t)new_sec_i64;
                god_write_le32(buf + off + 4, new_sec);
                entries_done++;

                if ((attr & XDVDFS_ATTR_DIR) && !sector_in_visited_list(visited_secs, v_count, new_sec)) {
                    if (v_count >= v_cap) {
                        v_cap *= 2;
                        uint32_t *nv = (uint32_t *)realloc(visited_secs, v_cap * sizeof(uint32_t));
                        if (nv) visited_secs = nv;
                    }
                    if (q_tail >= q_cap) {
                        q_cap *= 2;
                        gdfx_dir_job_t *nq = (gdfx_dir_job_t *)realloc(queue, q_cap * sizeof(gdfx_dir_job_t));
                        if (nq) queue = nq;
                    }
                    if (v_count < v_cap && q_tail < q_cap) {
                        visited_secs[v_count++] = new_sec;
                        queue[q_tail++] = (gdfx_dir_job_t){ new_sec, entry_sz };
                    }
                }
            }

            if (left_w != 0 && left_w != 0xFFFF && (uint32_t)left_w * 4 + 14 <= job.size && sp < 8192) {
                stk[sp++] = (uint32_t)left_w * 4;
            }
            if (right_w != 0 && right_w != 0xFFFF && (uint32_t)right_w * 4 + 14 <= job.size && sp < 8192) {
                stk[sp++] = (uint32_t)right_w * 4;
            }
        }

        free(wvis);
        free(stk);

        if (rc == 0) {
            if (fseeko(dest_fp, (off_t)file_off, SEEK_SET) != 0 ||
                fwrite(buf, 1, job.size, dest_fp) != job.size) {
                rc = -6;
            } else {
                dirs_done++;
            }
        }
        free(buf);
        if (rc != 0) break;
    }

    free(queue);
    free(visited_secs);
    if (out_rebased_dirs) *out_rebased_dirs = dirs_done;
    if (out_rebased_entries) *out_rebased_entries = entries_done;
    return rc;
}

/* ============================================================================
 * 5. Public Streaming Entry Points (xiso_convert_god_to_iso_ex & wrapper)
 * ============================================================================ */

int xiso_convert_god_to_iso_ex(
    const char *data_dir_path,
    const char *dest_iso_path,
    xiso_god_progress_cb progress_cb,
    void *user_data,
    xiso_god_result_t *out_result
) {
    if (out_result) memset(out_result, 0, sizeof(*out_result));
    if (!data_dir_path || !dest_iso_path) return -1;

    g_xiso_cancel_flag = 0;

    svod_stream_t svod;
    if (svod_stream_init(&svod, data_dir_path) != 0) {
        return -2;
    }

    svod_header_info_t hdr;
    discover_svod_header_for_data_dir(data_dir_path, &hdr);

    uint64_t vd_stream_off = 0;
    uint8_t vd_sector[XDVDFS_SECTOR_SIZE];
    if (!svod_probe_vd(&svod, &vd_stream_off, vd_sector)) {
        svod_stream_close(&svod);
        return -10;
    }

    uint64_t vd_stream_sec = vd_stream_off / XDVDFS_SECTOR_SIZE;
    uint32_t orig_root_sec = god_read_le32(vd_sector + 0x14);
    uint32_t root_dir_size = god_read_le32(vd_sector + 0x18);

    int64_t gdf_to_stream_delta = (int64_t)vd_stream_sec - 32;
    bool delta_verified = detect_best_gdf_to_stream_delta(
        &svod, &hdr, vd_stream_sec, orig_root_sec, root_dir_size, &gdf_to_stream_delta
    );

    bool use_fast_path = (vd_stream_sec >= 32) && (gdf_to_stream_delta == (int64_t)vd_stream_sec - 32);
    uint64_t copy_start_sec = 0;
    int64_t sector_delta = 0;
    uint32_t final_root_sec = orig_root_sec;

    if (use_fast_path) {
        copy_start_sec = vd_stream_sec - 32;
        sector_delta = 0;
        final_root_sec = orig_root_sec;
    } else {
        uint64_t fallback_min = vd_stream_sec + 1;
        copy_start_sec = delta_verified
            ? find_min_referenced_stream_sector(&svod, orig_root_sec, root_dir_size, gdf_to_stream_delta, fallback_min)
            : fallback_min;
        sector_delta = 33 + gdf_to_stream_delta - (int64_t)copy_start_sec;
        int64_t rebased_root_i64 = (int64_t)orig_root_sec + sector_delta;
        if (rebased_root_i64 < 33) {
            svod_stream_close(&svod);
            return -11;
        }
        final_root_sec = (uint32_t)rebased_root_i64;
    }

    uint64_t skip_leading_bytes = copy_start_sec * XDVDFS_SECTOR_SIZE;
    uint64_t expected_payload_bytes = (svod.total_clean_bytes > skip_leading_bytes)
        ? (svod.total_clean_bytes - skip_leading_bytes) : 0;
    uint64_t expected_total_bytes = use_fast_path
        ? expected_payload_bytes : (33ULL * XDVDFS_SECTOR_SIZE + expected_payload_bytes);

    svod_stream_close(&svod);

    FILE *out_fp = fopen(dest_iso_path, "w+b");
    if (!out_fp) return -3;

    uint8_t *buf = (uint8_t *)malloc(SVOD_L0_DATA_SIZE);
    if (!buf) {
        fclose(out_fp);
        remove(dest_iso_path);
        return -4;
    }

    uint64_t total_written = 0;

    if (!use_fast_path) {
        uint8_t zero_sec[XDVDFS_SECTOR_SIZE];
        memset(zero_sec, 0, sizeof(zero_sec));
        for (int s = 0; s < 32; s++) {
            if (fwrite(zero_sec, 1, XDVDFS_SECTOR_SIZE, out_fp) != XDVDFS_SECTOR_SIZE) {
                free(buf);
                fclose(out_fp);
                remove(dest_iso_path);
                return -5;
            }
            total_written += XDVDFS_SECTOR_SIZE;
        }
        uint8_t patched_vd[XDVDFS_SECTOR_SIZE];
        memcpy(patched_vd, vd_sector, XDVDFS_SECTOR_SIZE);
        god_write_le32(patched_vd + 0x14, final_root_sec);
        if (fwrite(patched_vd, 1, XDVDFS_SECTOR_SIZE, out_fp) != XDVDFS_SECTOR_SIZE) {
            free(buf);
            fclose(out_fp);
            remove(dest_iso_path);
            return -5;
        }
        total_written += XDVDFS_SECTOR_SIZE;
    }

    uint64_t remaining_skip = skip_leading_bytes;
    char cpath[1200];

    for (uint32_t c = 0; c < svod.chunk_count; c++) {
        if (g_xiso_cancel_flag) {
            free(buf);
            fclose(out_fp);
            remove(dest_iso_path);
            return -99;
        }
        if (!god_find_chunk_path(data_dir_path, c, cpath, sizeof(cpath))) break;

        char label[32];
        snprintf(label, sizeof(label), "Data%04u", c);
        if (progress_cb) {
            progress_cb(label, c + 1, svod.chunk_count, total_written, expected_total_bytes, user_data);
        }

        FILE *in_fp = fopen(cpath, "rb");
        if (!in_fp) {
            free(buf);
            fclose(out_fp);
            remove(dest_iso_path);
            return -6;
        }

        /* Skip Level-1 Hash Table (0x1000 bytes) */
        if (fseeko(in_fp, (off_t)SVOD_HASH_SIZE, SEEK_SET) != 0) {
            fclose(in_fp);
            continue;
        }

        uint32_t l0_counter = 0;
        while (1) {
            if (g_xiso_cancel_flag) {
                fclose(in_fp);
                free(buf);
                fclose(out_fp);
                remove(dest_iso_path);
                return -99;
            }
            /* Skip Level-0 Hash Table (0x1000 bytes) */
            if (fseeko(in_fp, (off_t)SVOD_HASH_SIZE, SEEK_CUR) != 0) break;
            size_t r = fread(buf, 1, SVOD_L0_DATA_SIZE, in_fp);
            if (r == 0) break;

            size_t write_off = 0;
            size_t write_len = r;
            if (remaining_skip > 0) {
                if (remaining_skip >= r) {
                    remaining_skip -= r;
                    if (r < SVOD_L0_DATA_SIZE) break;
                    continue;
                } else {
                    write_off = (size_t)remaining_skip;
                    write_len = r - write_off;
                    remaining_skip = 0;
                }
            }

            if (write_len > 0) {
                if (fwrite(buf + write_off, 1, write_len, out_fp) != write_len) {
                    fclose(in_fp);
                    free(buf);
                    fclose(out_fp);
                    remove(dest_iso_path);
                    return -7;
                }
                total_written += write_len;
            }

            l0_counter++;
            if (progress_cb && (l0_counter % 8 == 0)) {
                progress_cb(label, c + 1, svod.chunk_count, total_written, expected_total_bytes, user_data);
            }

            if (r < SVOD_L0_DATA_SIZE) break;
        }
        fclose(in_fp);
    }

    uint64_t mod = total_written % XDVDFS_SECTOR_SIZE;
    if (mod != 0) {
        size_t pad = (size_t)(XDVDFS_SECTOR_SIZE - mod);
        memset(buf, 0, pad);
        fwrite(buf, 1, pad, out_fp);
        total_written += pad;
    }
    free(buf);
    fflush(out_fp);

    uint32_t rebased_dirs = 0;
    uint32_t rebased_entries = 0;
    if (!use_fast_path && sector_delta != 0) {
        if (progress_cb) {
            progress_cb("Rebase GDFX...", svod.chunk_count, svod.chunk_count, total_written, total_written, user_data);
        }
        int rrc = rebase_gdfx_directories_in_place(
            out_fp, final_root_sec, root_dir_size, sector_delta, &rebased_dirs, &rebased_entries
        );
        if (rrc != 0) {
            fclose(out_fp);
            remove(dest_iso_path);
            return -12;
        }
    }

    fclose(out_fp);

    /* Post-conversion validation via native XDVDFS inspector */
    bool validated_ok = false;
    bool found_default_xex = false;
    uint32_t validated_files = 0;
    {
        xiso_volume_info_t vinfo;
        const uint32_t max_nodes = 16384;
        xiso_node_t *nodes = (xiso_node_t *)malloc(max_nodes * sizeof(xiso_node_t));
        uint32_t ncnt = 0;
        if (nodes) {
            int irc = xiso_inspect_image(dest_iso_path, &vinfo, nodes, max_nodes, &ncnt);
            if (irc == 0 && vinfo.partition_offset == 0 && vinfo.total_files > 0) {
                validated_ok = true;
                validated_files = vinfo.total_files;
                for (uint32_t i = 0; i < ncnt; i++) {
                    if (!nodes[i].is_directory &&
                        (strcasecmp(nodes[i].name, "default.xex") == 0 ||
                         strcasecmp(nodes[i].name, "default.xbe") == 0)) {
                        found_default_xex = true;
                        break;
                    }
                }
            }
            free(nodes);
        }
    }

    if (out_result) {
        out_result->has_svod_header = hdr.has_header;
        out_result->enhanced_gdf_layout = hdr.enhanced_gdf_layout;
        out_result->svod_data_block_count = hdr.data_block_count;
        out_result->svod_start_data_block = hdr.start_data_block;
        out_result->vd_stream_offset = vd_stream_off;
        out_result->orig_root_dir_sector = orig_root_sec;
        out_result->final_root_dir_sector = final_root_sec;
        out_result->root_dir_size = root_dir_size;
        out_result->gdf_to_stream_delta = gdf_to_stream_delta;
        out_result->sector_delta_applied = sector_delta;
        out_result->rebased_dirs = rebased_dirs;
        out_result->rebased_entries = rebased_entries;
        out_result->validated_ok = validated_ok;
        out_result->found_default_xex = found_default_xex;
        out_result->validated_total_files = validated_files;
        out_result->output_size_bytes = total_written;
        snprintf(
            out_result->diag_summary,
            sizeof(out_result->diag_summary),
            "hdr=%d egdf=%d startBlk=0x%X blkCnt=%u vdOff=0x%llX root=%u->%u(sz=%u) gdfDelta=%lld secDelta=%lld rebased=%u dirs/%u entries valid=%d xex=%d files=%u",
            hdr.has_header ? 1 : 0,
            hdr.enhanced_gdf_layout ? 1 : 0,
            hdr.start_data_block,
            hdr.data_block_count,
            (unsigned long long)vd_stream_off,
            orig_root_sec,
            final_root_sec,
            root_dir_size,
            (long long)gdf_to_stream_delta,
            (long long)sector_delta,
            rebased_dirs,
            rebased_entries,
            validated_ok ? 1 : 0,
            found_default_xex ? 1 : 0,
            validated_files
        );
    }

    return validated_ok ? 0 : -13;
}

typedef struct {
    xiso_progress_cb legacy_cb;
    void *legacy_user;
} god_legacy_cb_ctx_t;

static void god_legacy_progress_bridge(
    const char *current_chunk,
    uint32_t current_chunk_index,
    uint32_t total_chunks,
    uint64_t bytes_processed,
    uint64_t total_bytes,
    void *user_data
) {
    (void)bytes_processed;
    (void)total_bytes;
    god_legacy_cb_ctx_t *ctx = (god_legacy_cb_ctx_t *)user_data;
    if (ctx && ctx->legacy_cb) {
        ctx->legacy_cb(current_chunk, current_chunk_index, total_chunks, ctx->legacy_user);
    }
}

int xiso_convert_god_to_iso(
    const char *data_dir_path,
    const char *dest_iso_path,
    xiso_progress_cb progress_cb,
    void *user_data
) {
    god_legacy_cb_ctx_t ctx = { progress_cb, user_data };
    xiso_god_result_t res;
    return xiso_convert_god_to_iso_ex(
        data_dir_path,
        dest_iso_path,
        progress_cb ? god_legacy_progress_bridge : NULL,
        &ctx,
        &res
    );
}
