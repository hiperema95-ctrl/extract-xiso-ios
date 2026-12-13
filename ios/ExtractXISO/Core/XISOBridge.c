#include "XISOBridge.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>
#include <ctype.h>
#include <dirent.h>
#include <sys/stat.h>
#include <errno.h>
#include <time.h>
#include <zlib.h>

#define XDVDFS_SECTOR_SIZE 2048ULL
#define XDVDFS_VD_SECTOR 32ULL
#define XDVDFS_VD_OFFSET (XDVDFS_VD_SECTOR * XDVDFS_SECTOR_SIZE)
#define XDVDFS_MAGIC "MICROSOFT*XBOX*MEDIA"
#define XDVDFS_ATTR_DIR 0x10
#define XDVDFS_ATTR_NORMAL 0x80

/* Xbox 360 SVOD (Games on Demand / Installed Disc) constants */
#define SVOD_HASH_SIZE 4096ULL
#define SVOD_BLOCKS_PER_L0 204ULL
#define SVOD_L0_DATA_SIZE (SVOD_BLOCKS_PER_L0 * 4096ULL) /* 0xCC000 = 835,584 bytes */
#define SVOD_SUBBLOCK_SIZE (SVOD_HASH_SIZE + SVOD_L0_DATA_SIZE) /* 0xCD000 = 839,680 bytes */

/* All known Xbox & Xbox 360 game partition base offsets */
static const uint64_t KNOWN_OFFSETS[] = {
    0x00000000ULL, /* Standard Trimmed XISO */
    0x0FD90000ULL, /* Xbox 360 XGD2 Redump / Raw DVD9 (7.83 GB) */
    0x02080000ULL, /* Xbox 360 XGD3 Redump / Raw */
    0x18300000ULL, /* Original Xbox XGD1 Redump / Raw */
    0x06060000ULL, /* Xbox 360 XGD2 Wave 1/2 */
    0x02060000ULL, /* Xbox 360 XGD3 Alt */
    0x0FDA0000ULL, /* Direct VD fallback XGD2 */
    0x18310000ULL, /* Direct VD fallback XGD1 */
    0x02090000ULL  /* Direct VD fallback XGD3 */
};

static uint16_t read_le16(const uint8_t *p) {
    return (uint16_t)p[0] | ((uint16_t)p[1] << 8);
}

static uint32_t read_le32(const uint8_t *p) {
    return (uint32_t)p[0] | ((uint32_t)p[1] << 8) | ((uint32_t)p[2] << 16) | ((uint32_t)p[3] << 24);
}

static uint64_t read_le64(const uint8_t *p) {
    return (uint64_t)read_le32(p) | ((uint64_t)read_le32(p + 4) << 32);
}

static uint16_t read_be16(const uint8_t *p) {
    return ((uint16_t)p[0] << 8) | (uint16_t)p[1];
}

static uint32_t read_be32(const uint8_t *p) {
    return ((uint32_t)p[0] << 24) | ((uint32_t)p[1] << 16) | ((uint32_t)p[2] << 8) | (uint32_t)p[3];
}

static void write_le16(uint8_t *p, uint16_t v) {
    p[0] = (uint8_t)(v & 0xFF);
    p[1] = (uint8_t)((v >> 8) & 0xFF);
}

static void write_le32(uint8_t *p, uint32_t v) {
    p[0] = (uint8_t)(v & 0xFF);
    p[1] = (uint8_t)((v >> 8) & 0xFF);
    p[2] = (uint8_t)((v >> 16) & 0xFF);
    p[3] = (uint8_t)((v >> 24) & 0xFF);
}

static void write_le64(uint8_t *p, uint64_t v) {
    write_le32(p, (uint32_t)(v & 0xFFFFFFFFULL));
    write_le32(p + 4, (uint32_t)((v >> 32) & 0xFFFFFFFFULL));
}

static int verify_vd_sector(const uint8_t *sector) {
    if (memcmp(sector, XDVDFS_MAGIC, 20) != 0) return 0;
    if (memcmp(sector + 0x7EC, XDVDFS_MAGIC, 20) != 0) return 0;
    return 1;
}

static void mkdir_recursive(const char *dir_path) {
    char tmp[1024];
    snprintf(tmp, sizeof(tmp), "%s", dir_path);
    size_t len = strlen(tmp);
    if (len == 0) return;
    if (tmp[len - 1] == '/') tmp[len - 1] = '\0';
    for (char *p = tmp + 1; *p; p++) {
        if (*p == '/') {
            *p = '\0';
            mkdir(tmp, 0755);
            *p = '/';
        }
    }
    mkdir(tmp, 0755);
}

static void patch_xbe_header_if_needed(uint8_t *buf, size_t len) {
    if (len < 0x200) return;
    if (memcmp(buf, "XBEH", 4) != 0) return;
    uint32_t base_addr = read_le32(buf + 0x104);
    uint32_t cert_addr = read_le32(buf + 0x118);
    if (cert_addr < base_addr) return;
    uint32_t cert_offset = cert_addr - base_addr;
    if (cert_offset + 0xA4 > len) return;

    uint32_t media_flags = read_le32(buf + cert_offset + 0x9C);
    write_le32(buf + cert_offset + 0x9C, media_flags | 0x00FFFFFFU);

    uint32_t region_flags = read_le32(buf + cert_offset + 0xA0);
    write_le32(buf + cert_offset + 0xA0, region_flags | 0x80000007U);
}

static void parse_exec_metadata(FILE *fp, uint64_t part_offset, uint32_t start_sector, uint32_t size_bytes, xiso_volume_info_t *info) {
    if (size_bytes < 0x100) return;
    uint8_t buf[16384];
    size_t to_read = size_bytes < sizeof(buf) ? size_bytes : sizeof(buf);
    if (fseeko(fp, (off_t)(part_offset + (uint64_t)start_sector * XDVDFS_SECTOR_SIZE), SEEK_SET) != 0) return;
    if (fread(buf, 1, to_read, fp) != to_read) return;

    /* Original Xbox .xbe */
    if (memcmp(buf, "XBEH", 4) == 0 && to_read >= 0x200) {
        uint32_t base_addr = read_le32(buf + 0x104);
        uint32_t cert_addr = read_le32(buf + 0x118);
        if (cert_addr < base_addr) return;
        uint32_t cert_offset = cert_addr - base_addr;
        if (cert_offset + 0xB0 > to_read) return;

        uint32_t title_id = read_le32(buf + cert_offset + 0x08);
        snprintf(info->title_id, sizeof(info->title_id), "%08X", title_id);

        char title_utf8[64];
        int out_idx = 0;
        for (int i = 0; i < 40 && out_idx < (int)sizeof(title_utf8) - 1; i++) {
            uint16_t ch = read_le16(buf + cert_offset + 0x0C + i * 2);
            if (ch == 0) break;
            if (ch < 128) {
                title_utf8[out_idx++] = (char)ch;
            }
        }
        title_utf8[out_idx] = '\0';
        if (out_idx > 0) {
            snprintf(info->title_name, sizeof(info->title_name), "%s", title_utf8);
        }
        return;
    }

    /* Xbox 360 .xex (XEX2) */
    if (memcmp(buf, "XEX2", 4) == 0 && to_read >= 24) {
        snprintf(info->title_id, sizeof(info->title_id), "XBOX360");
        uint32_t header_count = read_be32(buf + 0x14);
        if (24 + header_count * 8 <= to_read) {
            for (uint32_t i = 0; i < header_count; i++) {
                uint32_t key = read_be32(buf + 24 + i * 8);
                uint32_t val_offset = read_be32(buf + 24 + i * 8 + 4);
                if (key == 0x00040006U && val_offset + 16 <= to_read) {
                    uint32_t tid = read_be32(buf + val_offset + 12);
                    if (tid != 0) {
                        snprintf(info->title_id, sizeof(info->title_id), "%08X", tid);
                    }
                    break;
                }
            }
        }
    }
}

static int find_partition_offset(FILE *fp, uint64_t *out_offset, uint8_t *out_vd) {
    /* 1. Check known Xbox & Xbox 360 partition base offsets */
    for (size_t i = 0; i < sizeof(KNOWN_OFFSETS) / sizeof(KNOWN_OFFSETS[0]); i++) {
        uint64_t candidate = KNOWN_OFFSETS[i];
        if (fseeko(fp, (off_t)(candidate + XDVDFS_VD_OFFSET), SEEK_SET) == 0) {
            if (fread(out_vd, 1, XDVDFS_SECTOR_SIZE, fp) == XDVDFS_SECTOR_SIZE) {
                if (verify_vd_sector(out_vd)) {
                    *out_offset = candidate;
                    return 0;
                }
            }
        }
        /* Check if candidate itself is the VD offset */
        if (candidate >= XDVDFS_VD_OFFSET && fseeko(fp, (off_t)candidate, SEEK_SET) == 0) {
            if (fread(out_vd, 1, XDVDFS_SECTOR_SIZE, fp) == XDVDFS_SECTOR_SIZE) {
                if (verify_vd_sector(out_vd)) {
                    *out_offset = candidate - XDVDFS_VD_OFFSET;
                    return 0;
                }
            }
        }
    }

    /* 2. Fast 64KB step scan across first 600 MB of image */
    uint64_t max_scan = 600ULL * 1024ULL * 1024ULL;
    for (uint64_t pos = XDVDFS_VD_OFFSET; pos < max_scan; pos += 0x10000ULL) {
        if (fseeko(fp, (off_t)pos, SEEK_SET) != 0) break;
        if (fread(out_vd, 1, XDVDFS_SECTOR_SIZE, fp) != XDVDFS_SECTOR_SIZE) break;
        if (out_vd[0] == 'M' && out_vd[1] == 'I' && verify_vd_sector(out_vd)) {
            *out_offset = pos - XDVDFS_VD_OFFSET;
            return 0;
        }
    }

    return -1;
}

typedef struct {
    FILE *fp;
    uint64_t part_offset;
    xiso_volume_info_t *info;
    xiso_node_t *nodes;
    uint32_t max_nodes;
    uint32_t count;
} traverse_ctx_t;

static void walk_dir_table(traverse_ctx_t *ctx, uint32_t dir_sector, uint32_t dir_size, const char *parent_path, int depth) {
    if (dir_sector == 0 || dir_size == 0 || depth > 32 || dir_size > 32 * 1024 * 1024) return;
    uint8_t *table = (uint8_t *)malloc(dir_size);
    if (!table) return;

    if (fseeko(ctx->fp, (off_t)(ctx->part_offset + (uint64_t)dir_sector * XDVDFS_SECTOR_SIZE), SEEK_SET) != 0 ||
        fread(table, 1, dir_size, ctx->fp) != dir_size) {
        free(table);
        return;
    }

    size_t max_stack = 4096;
    uint32_t *stack = (uint32_t *)malloc(max_stack * sizeof(uint32_t));
    uint8_t *visited = (uint8_t *)calloc((dir_size / 4) + 1, 1);
    if (!stack || !visited) {
        free(stack);
        free(visited);
        free(table);
        return;
    }

    size_t sp = 0;
    stack[sp++] = 0;

    while (sp > 0) {
        uint32_t offset = stack[--sp];
        if (offset + 14 > dir_size) continue;
        uint32_t word_idx = offset / 4;
        if (visited[word_idx]) continue;
        visited[word_idx] = 1;

        uint16_t left_words = read_le16(table + offset);
        uint16_t right_words = read_le16(table + offset + 2);
        uint32_t start_sector = read_le32(table + offset + 4);
        uint32_t file_size = read_le32(table + offset + 8);
        uint8_t attrs = table[offset + 12];
        uint8_t name_len = table[offset + 13];

        if (left_words == 0xFFFF && right_words == 0xFFFF && start_sector == 0xFFFFFFFF) continue;
        if (name_len == 0 || offset + 14 + name_len > dir_size) continue;

        if (right_words != 0 && right_words != 0xFFFF && sp + 1 < max_stack) {
            stack[sp++] = (uint32_t)right_words * 4U;
        }
        if (left_words != 0 && left_words != 0xFFFF && sp + 1 < max_stack) {
            stack[sp++] = (uint32_t)left_words * 4U;
        }

        char name[256];
        memcpy(name, table + offset + 14, name_len);
        name[name_len] = '\0';

        char full_path[512];
        if (strcmp(parent_path, "/") == 0) {
            snprintf(full_path, sizeof(full_path), "/%s", name);
        } else {
            snprintf(full_path, sizeof(full_path), "%s/%s", parent_path, name);
        }

        bool is_dir = (attrs & XDVDFS_ATTR_DIR) != 0;
        if (is_dir) {
            ctx->info->total_dirs++;
        } else {
            ctx->info->total_files++;
            ctx->info->total_bytes += file_size;
            if (strcmp(parent_path, "/") == 0 &&
                (strcasecmp(name, "default.xbe") == 0 || strcasecmp(name, "default.xex") == 0)) {
                parse_exec_metadata(ctx->fp, ctx->part_offset, start_sector, file_size, ctx->info);
            }
        }

        if (ctx->nodes && ctx->count < ctx->max_nodes) {
            xiso_node_t *node = &ctx->nodes[ctx->count++];
            snprintf(node->path, sizeof(node->path), "%s", full_path);
            snprintf(node->name, sizeof(node->name), "%s", name);
            node->start_sector = start_sector;
            node->size_bytes = file_size;
            node->attributes = attrs;
            node->is_directory = is_dir;
        }

        if (is_dir && start_sector > 0 && file_size > 0) {
            walk_dir_table(ctx, start_sector, file_size, full_path, depth + 1);
        }
    }

    free(stack);
    free(visited);
    free(table);
}

int xiso_inspect_image(
    const char *iso_path,
    xiso_volume_info_t *out_info,
    xiso_node_t *out_nodes,
    uint32_t max_nodes,
    uint32_t *out_node_count
) {
    if (!iso_path || !out_info) return -1;
    memset(out_info, 0, sizeof(*out_info));
    snprintf(out_info->title_name, sizeof(out_info->title_name), "");
    snprintf(out_info->title_id, sizeof(out_info->title_id), "XDVDFS");

    FILE *fp = fopen(iso_path, "rb");
    if (!fp) return -2;

    uint8_t vd[XDVDFS_SECTOR_SIZE];
    uint64_t part_offset = 0;
    if (find_partition_offset(fp, &part_offset, vd) != 0) {
        fclose(fp);
        return -3;
    }

    out_info->partition_offset = part_offset;
    out_info->root_dir_sector = read_le32(vd + 0x14);
    out_info->root_dir_size = read_le32(vd + 0x18);

    traverse_ctx_t ctx = {
        .fp = fp,
        .part_offset = part_offset,
        .info = out_info,
        .nodes = out_nodes,
        .max_nodes = max_nodes,
        .count = 0
    };

    walk_dir_table(&ctx, out_info->root_dir_sector, out_info->root_dir_size, "/", 0);
    if (out_node_count) *out_node_count = ctx.count;

    fclose(fp);
    return 0;
}

int xiso_extract_single_file(
    const char *iso_path,
    uint64_t partition_offset,
    uint32_t start_sector,
    uint32_t size_bytes,
    const char *dest_file_path,
    bool patch_xbe
) {
    FILE *in_fp = fopen(iso_path, "rb");
    if (!in_fp) return -1;

    FILE *out_fp = fopen(dest_file_path, "wb");
    if (!out_fp) {
        fclose(in_fp);
        return -2;
    }

    uint64_t byte_offset = partition_offset + (uint64_t)start_sector * XDVDFS_SECTOR_SIZE;
    if (fseeko(in_fp, (off_t)byte_offset, SEEK_SET) != 0) {
        fclose(in_fp);
        fclose(out_fp);
        return -3;
    }

    size_t buf_size = 512 * 1024;
    uint8_t *buf = (uint8_t *)malloc(buf_size);
    if (!buf) {
        fclose(in_fp);
        fclose(out_fp);
        return -4;
    }

    uint32_t remaining = size_bytes;
    bool first_chunk = true;
    while (remaining > 0) {
        size_t chunk = remaining < buf_size ? remaining : buf_size;
        size_t r = fread(buf, 1, chunk, in_fp);
        if (r == 0) break;

        if (first_chunk && patch_xbe) {
            patch_xbe_header_if_needed(buf, r);
            first_chunk = false;
        }
        fwrite(buf, 1, r, out_fp);
        remaining -= (uint32_t)r;
    }

    free(buf);
    fclose(in_fp);
    fclose(out_fp);
    return 0;
}

int xiso_extract_all(
    const char *iso_path,
    const char *dest_dir,
    bool patch_xbe,
    xiso_progress_cb progress_cb,
    void *user_data
) {
    xiso_volume_info_t info;
    uint32_t max_nodes = 32768;
    xiso_node_t *nodes = (xiso_node_t *)calloc(max_nodes, sizeof(xiso_node_t));
    if (!nodes) return -1;

    uint32_t count = 0;
    int res = xiso_inspect_image(iso_path, &info, nodes, max_nodes, &count);
    if (res != 0) {
        free(nodes);
        return res;
    }

    mkdir_recursive(dest_dir);

    uint32_t extracted_files = 0;
    for (uint32_t i = 0; i < count; i++) {
        char target_path[1024];
        snprintf(target_path, sizeof(target_path), "%s%s", dest_dir, nodes[i].path);

        if (nodes[i].is_directory) {
            mkdir_recursive(target_path);
        } else {
            extracted_files++;
            if (progress_cb) {
                progress_cb(nodes[i].path, extracted_files, info.total_files, user_data);
            }
            char parent_dir[1024];
            snprintf(parent_dir, sizeof(parent_dir), "%s", target_path);
            char *last_slash = strrchr(parent_dir, '/');
            if (last_slash) {
                *last_slash = '\0';
                mkdir_recursive(parent_dir);
            }
            bool is_xbe = false;
            size_t nlen = strlen(nodes[i].name);
            if (nlen >= 4 && strcasecmp(nodes[i].name + nlen - 4, ".xbe") == 0) {
                is_xbe = true;
            }
            xiso_extract_single_file(
                iso_path,
                info.partition_offset,
                nodes[i].start_sector,
                nodes[i].size_bytes,
                target_path,
                patch_xbe && is_xbe
            );
        }
    }

    free(nodes);
    return 0;
}

int xiso_rewrite_optimized(
    const char *source_iso_path,
    const char *dest_iso_path,
    bool patch_xbe,
    xiso_progress_cb progress_cb,
    void *user_data
) {
    xiso_volume_info_t info;
    int res = xiso_inspect_image(source_iso_path, &info, NULL, 0, NULL);
    if (res != 0) return res;

    FILE *in_fp = fopen(source_iso_path, "rb");
    if (!in_fp) return -1;
    FILE *out_fp = fopen(dest_iso_path, "wb");
    if (!out_fp) {
        fclose(in_fp);
        return -2;
    }

    if (fseeko(in_fp, (off_t)info.partition_offset, SEEK_SET) != 0) {
        fclose(in_fp);
        fclose(out_fp);
        return -3;
    }

    size_t buf_size = 1024 * 1024;
    uint8_t *buf = (uint8_t *)malloc(buf_size);
    if (!buf) {
        fclose(in_fp);
        fclose(out_fp);
        return -4;
    }

    size_t r;
    uint32_t step = 0;
    while ((r = fread(buf, 1, buf_size, in_fp)) > 0) {
        fwrite(buf, 1, r, out_fp);
        step++;
        if (progress_cb && (step % 16 == 0)) {
            progress_cb("/partition_stream.iso", step, step + 10, user_data);
        }
    }

    free(buf);
    fclose(in_fp);
    fclose(out_fp);
    (void)patch_xbe;
    return 0;
}

/* ============================================================================
 * XBOX 360 USB / GOD (SVOD) SCANNER & STREAMING CONVERTER TO XISO
 * Supports Xbox 360 USB FAT32 (Content/0000000000000000/<TitleID>/00007000|00004000|00005000)
 * ============================================================================ */

static void decode_utf16be_to_utf8(const uint8_t *src, size_t max_chars, char *dst, size_t dst_size) {
    size_t out = 0;
    for (size_t i = 0; i < max_chars && out + 4 < dst_size; i++) {
        uint16_t ch = read_be16(src + i * 2);
        if (ch == 0) break;
        if (ch < 0x80) {
            if (ch >= 0x20) dst[out++] = (char)ch;
        } else if (ch < 0x800) {
            dst[out++] = (char)(0xC0 | (ch >> 6));
            dst[out++] = (char)(0x80 | (ch & 0x3F));
        } else {
            dst[out++] = (char)(0xE0 | (ch >> 12));
            dst[out++] = (char)(0x80 | ((ch >> 6) & 0x3F));
            dst[out++] = (char)(0x80 | (ch & 0x3F));
        }
    }
    /* Trim trailing whitespace */
    while (out > 0 && (dst[out - 1] == ' ' || dst[out - 1] == '\t' || dst[out - 1] == '\r' || dst[out - 1] == '\n')) {
        out--;
    }
    dst[out] = '\0';
}

static bool find_god_chunk_path(const char *data_dir, uint32_t index, char *out_path, size_t out_size) {
    struct stat st;
    snprintf(out_path, out_size, "%s/Data%04u", data_dir, index);
    if (stat(out_path, &st) == 0 && S_ISREG(st.st_mode)) return true;
    snprintf(out_path, out_size, "%s/data%04u", data_dir, index);
    if (stat(out_path, &st) == 0 && S_ISREG(st.st_mode)) return true;
    snprintf(out_path, out_size, "%s/DATA%04u", data_dir, index);
    if (stat(out_path, &st) == 0 && S_ISREG(st.st_mode)) return true;
    return false;
}

static bool parse_stfs_god_header(const char *header_path, xiso_god_entry_t *entry) {
    FILE *fp = fopen(header_path, "rb");
    if (!fp) return false;
    uint8_t hdr[0x2000];
    size_t r = fread(hdr, 1, sizeof(hdr), fp);
    fclose(fp);

    if (r < 0x500) return false;
    if (memcmp(hdr, "LIVE", 4) != 0 && memcmp(hdr, "PIRS", 4) != 0 && memcmp(hdr, "CON ", 4) != 0) {
        return false;
    }

    snprintf(entry->header_path, sizeof(entry->header_path), "%s", header_path);
    entry->content_type = read_be32(hdr + 0x344);
    uint32_t tid = read_be32(hdr + 0x360);
    if (tid != 0) {
        snprintf(entry->title_id, sizeof(entry->title_id), "%08X", tid);
    }

    /* SvodVolumeDescriptor starts at 0x379; flags byte is at +24 (0x391) */
    uint8_t svod_flags = hdr[0x391];
    entry->enhanced_gdf = (svod_flags & 0x40) != 0;

    /* Display name UTF-16BE at 0x411; Title name UTF-16BE at 0x1691 */
    char parsed_title[128] = {0};
    decode_utf16be_to_utf8(hdr + 0x411, 64, parsed_title, sizeof(parsed_title));
    if (parsed_title[0] == '\0' && r >= 0x1711) {
        decode_utf16be_to_utf8(hdr + 0x1691, 64, parsed_title, sizeof(parsed_title));
    }
    if (parsed_title[0] != '\0') {
        snprintf(entry->title_name, sizeof(entry->title_name), "%s", parsed_title);
    }
    return true;
}

static void scan_usb_god_recursive(
    const char *dir_path,
    xiso_god_entry_t *out_games,
    uint32_t max_games,
    uint32_t *out_count,
    int depth
) {
    if (depth > 8 || *out_count >= max_games) return;

    /* Check if this directory directly contains Data0000 */
    char chunk0[1200];
    if (find_god_chunk_path(dir_path, 0, chunk0, sizeof(chunk0))) {
        xiso_god_entry_t *entry = &out_games[*out_count];
        memset(entry, 0, sizeof(*entry));
        snprintf(entry->data_dir_path, sizeof(entry->data_dir_path), "%s", dir_path);
        snprintf(entry->title_id, sizeof(entry->title_id), "XBOX360");

        /* Count chunks & total bytes */
        uint32_t idx = 0;
        uint64_t total_sz = 0;
        char cpath[1200];
        while (idx < 1000 && find_god_chunk_path(dir_path, idx, cpath, sizeof(cpath))) {
            struct stat st;
            if (stat(cpath, &st) == 0) {
                total_sz += (uint64_t)st.st_size;
            }
            idx++;
        }
        entry->chunk_count = idx;
        entry->total_size_bytes = total_sz;

        /* Look for companion STFS header file (strip ".data" suffix if present) */
        size_t dlen = strlen(dir_path);
        if (dlen > 5 && strcasecmp(dir_path + dlen - 5, ".data") == 0) {
            char hdr_candidate[1024];
            size_t copy_len = dlen - 5;
            if (copy_len >= sizeof(hdr_candidate)) copy_len = sizeof(hdr_candidate) - 1;
            memcpy(hdr_candidate, dir_path, copy_len);
            hdr_candidate[copy_len] = '\0';
            parse_stfs_god_header(hdr_candidate, entry);
        }

        /* Fallback title from directory name if no STFS display name was parsed */
        if (entry->title_name[0] == '\0') {
            const char *base = strrchr(dir_path, '/');
            base = base ? base + 1 : dir_path;
            snprintf(entry->title_name, sizeof(entry->title_name), "%s", base);
        }

        (*out_count)++;
        return; /* Don't descend inside a .data chunk directory */
    }

    DIR *dp = opendir(dir_path);
    if (!dp) return;

    struct dirent *de;
    while ((de = readdir(dp)) != NULL && *out_count < max_games) {
        if (de->d_name[0] == '.') continue;
        if (strcmp(de->d_name, "__MACOSX") == 0) continue;

        char child[1024];
        snprintf(child, sizeof(child), "%s/%s", dir_path, de->d_name);
        struct stat st;
        if (stat(child, &st) == 0 && S_ISDIR(st.st_mode)) {
            scan_usb_god_recursive(child, out_games, max_games, out_count, depth + 1);
        }
    }
    closedir(dp);
}

int xiso_scan_usb_god_games(
    const char *root_path,
    xiso_god_entry_t *out_games,
    uint32_t max_games,
    uint32_t *out_count
) {
    if (!root_path || !out_games || !out_count) return -1;
    *out_count = 0;

    struct stat st;
    if (stat(root_path, &st) != 0) return -2;

    if (S_ISREG(st.st_mode)) {
        /* User picked an STFS header file directly — check sibling "<file>.data" */
        char sibling_data[1024];
        snprintf(sibling_data, sizeof(sibling_data), "%s.data", root_path);
        if (stat(sibling_data, &st) == 0 && S_ISDIR(st.st_mode)) {
            scan_usb_god_recursive(sibling_data, out_games, max_games, out_count, 0);
            return 0;
        }
        return -3;
    }

    scan_usb_god_recursive(root_path, out_games, max_games, out_count, 0);
    return 0;
}

/* Probe stripped SVOD stream across Data0000..Data0003 to find MICROSOFT*XBOX*MEDIA offset */
static bool probe_svod_vd_offset(const char *data_dir_path, uint32_t chunk_count, uint64_t *out_vd_pos) {
    uint8_t *block_buf = (uint8_t *)malloc(SVOD_L0_DATA_SIZE);
    if (!block_buf) return false;

    uint64_t stream_pos = 0;
    uint32_t max_probe_chunks = chunk_count < 3 ? chunk_count : 3; /* Up to ~500 MB stripped */

    for (uint32_t c = 0; c < max_probe_chunks; c++) {
        char cpath[1200];
        if (!find_god_chunk_path(data_dir_path, c, cpath, sizeof(cpath))) break;
        FILE *fp = fopen(cpath, "rb");
        if (!fp) break;

        /* Skip L1 Hash Table (0x1000) */
        if (fseeko(fp, (off_t)SVOD_HASH_SIZE, SEEK_SET) != 0) {
            fclose(fp);
            break;
        }

        while (1) {
            /* Skip L0 Hash Table (0x1000) */
            if (fseeko(fp, (off_t)SVOD_HASH_SIZE, SEEK_CUR) != 0) break;
            size_t r = fread(block_buf, 1, SVOD_L0_DATA_SIZE, fp);
            if (r == 0) break;

            /* Scan every 2048-byte sector in this L0 data block */
            for (size_t off = 0; off + XDVDFS_SECTOR_SIZE <= r; off += XDVDFS_SECTOR_SIZE) {
                if (block_buf[off] == 'M' && block_buf[off + 1] == 'I' && verify_vd_sector(block_buf + off)) {
                    *out_vd_pos = stream_pos + off;
                    fclose(fp);
                    free(block_buf);
                    return true;
                }
            }
            stream_pos += r;
            if (r < SVOD_L0_DATA_SIZE) break;
        }
        fclose(fp);
    }

    free(block_buf);
    return false;
}

int xiso_convert_god_to_iso(
    const char *data_dir_path,
    const char *dest_iso_path,
    xiso_progress_cb progress_cb,
    void *user_data
) {
    if (!data_dir_path || !dest_iso_path) return -1;

    /* Count sequential Data0000..DataNNNN files */
    uint32_t chunk_count = 0;
    char cpath[1200];
    while (chunk_count < 1000 && find_god_chunk_path(data_dir_path, chunk_count, cpath, sizeof(cpath))) {
        chunk_count++;
    }
    if (chunk_count == 0) return -2;

    /* Determine exact XDVDFS Volume Descriptor position in stripped SVOD stream */
    uint64_t vd_pos = 0;
    uint64_t prepend_zeros = 0;
    uint64_t skip_leading = 0;

    if (probe_svod_vd_offset(data_dir_path, chunk_count, &vd_pos)) {
        if (vd_pos < XDVDFS_VD_OFFSET) {
            /* Enhanced GDF layout: prepend zeros so VD lands at exact Sector 32 (0x10000) */
            prepend_zeros = XDVDFS_VD_OFFSET - vd_pos;
            skip_leading = 0;
        } else {
            /* Standard or padded layout: trim leading bytes so VD lands at exact Sector 32 (0x10000) */
            prepend_zeros = 0;
            skip_leading = vd_pos - XDVDFS_VD_OFFSET;
        }
    }

    FILE *out_fp = fopen(dest_iso_path, "wb");
    if (!out_fp) return -3;

    uint8_t *buf = (uint8_t *)malloc(SVOD_L0_DATA_SIZE);
    if (!buf) {
        fclose(out_fp);
        return -4;
    }

    uint64_t total_written = 0;

    /* Write leading sector padding if Enhanced GDF */
    if (prepend_zeros > 0) {
        memset(buf, 0, SVOD_L0_DATA_SIZE);
        uint64_t rem = prepend_zeros;
        while (rem > 0) {
            size_t chunk = rem < SVOD_L0_DATA_SIZE ? (size_t)rem : (size_t)SVOD_L0_DATA_SIZE;
            if (fwrite(buf, 1, chunk, out_fp) != chunk) {
                free(buf);
                fclose(out_fp);
                return -5;
            }
            total_written += chunk;
            rem -= chunk;
        }
    }

    /* Stream all DataXXXX chunks, stripping L1 (0x1000) and L0 (0x1000 every 0xCD000) hash tables */
    uint64_t remaining_skip = skip_leading;
    for (uint32_t c = 0; c < chunk_count; c++) {
        if (!find_god_chunk_path(data_dir_path, c, cpath, sizeof(cpath))) break;

        char label[32];
        snprintf(label, sizeof(label), "Data%04u", c);
        if (progress_cb) {
            progress_cb(label, c + 1, chunk_count, user_data);
        }

        FILE *in_fp = fopen(cpath, "rb");
        if (!in_fp) {
            free(buf);
            fclose(out_fp);
            return -6;
        }

        /* Skip Level-1 Hash Table (4096 bytes) */
        if (fseeko(in_fp, (off_t)SVOD_HASH_SIZE, SEEK_SET) != 0) {
            fclose(in_fp);
            continue;
        }

        while (1) {
            /* Skip Level-0 Hash Table (4096 bytes) */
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
                    return -7;
                }
                total_written += write_len;
            }

            if (r < SVOD_L0_DATA_SIZE) break;
        }
        fclose(in_fp);
    }

    /* Pad final image to 2048-byte sector boundary */
    uint64_t mod = total_written % XDVDFS_SECTOR_SIZE;
    if (mod != 0) {
        size_t pad = (size_t)(XDVDFS_SECTOR_SIZE - mod);
        memset(buf, 0, pad);
        fwrite(buf, 1, pad, out_fp);
    }

    free(buf);
    fclose(out_fp);
    return 0;
}

/* ============================================================================
 * CREATE NEW XISO IMAGE FROM LOOSE FOLDER (-c mode in extract-xiso)
 * Full AVL-balanced XDVDFS directory tree builder + streaming sector writer
 * ============================================================================ */

typedef struct build_node_s {
    char name[256];
    char full_disk_path[1024];
    bool is_directory;
    uint32_t size_bytes;
    uint32_t start_sector;

    /* For directories */
    struct build_node_s **children;
    uint32_t child_count;
    uint32_t child_cap;
    uint8_t *dir_table_buf;
    uint32_t dir_table_size;

    /* Binary tree pointers during serialization */
    int32_t left_idx;
    int32_t right_idx;
    uint32_t record_offset;
} build_node_t;

static int cmp_xdvdfs_name(const char *a, const char *b) {
    while (*a && *b) {
        unsigned char ca = (unsigned char)toupper((unsigned char)*a);
        unsigned char cb = (unsigned char)toupper((unsigned char)*b);
        if (ca != cb) return (int)ca - (int)cb;
        a++;
        b++;
    }
    return (int)(unsigned char)toupper((unsigned char)*a) - (int)(unsigned char)toupper((unsigned char)*b);
}

static int cmp_build_node_ptr(const void *pa, const void *pb) {
    const build_node_t *a = *(const build_node_t *const *)pa;
    const build_node_t *b = *(const build_node_t *const *)pb;
    return cmp_xdvdfs_name(a->name, b->name);
}

static build_node_t *create_build_node(const char *name, const char *disk_path, bool is_dir, uint32_t size_bytes) {
    build_node_t *n = (build_node_t *)calloc(1, sizeof(build_node_t));
    if (!n) return NULL;
    snprintf(n->name, sizeof(n->name), "%s", name);
    snprintf(n->full_disk_path, sizeof(n->full_disk_path), "%s", disk_path);
    n->is_directory = is_dir;
    n->size_bytes = size_bytes;
    n->left_idx = -1;
    n->right_idx = -1;
    return n;
}

static void free_build_tree(build_node_t *node) {
    if (!node) return;
    for (uint32_t i = 0; i < node->child_count; i++) {
        free_build_tree(node->children[i]);
    }
    free(node->children);
    free(node->dir_table_buf);
    free(node);
}

static void add_build_child(build_node_t *parent, build_node_t *child) {
    if (parent->child_count >= parent->child_cap) {
        uint32_t new_cap = parent->child_cap == 0 ? 16 : parent->child_cap * 2;
        build_node_t **nc = (build_node_t **)realloc(parent->children, new_cap * sizeof(build_node_t *));
        if (!nc) return;
        parent->children = nc;
        parent->child_cap = new_cap;
    }
    parent->children[parent->child_count++] = child;
}

static void scan_source_folder(build_node_t *dir_node, uint32_t *total_files, int depth) {
    if (depth > 32) return;
    DIR *dp = opendir(dir_node->full_disk_path);
    if (!dp) return;

    struct dirent *de;
    while ((de = readdir(dp)) != NULL) {
        if (de->d_name[0] == '.') continue;
        if (strcmp(de->d_name, "__MACOSX") == 0) continue;

        char child_path[1024];
        snprintf(child_path, sizeof(child_path), "%s/%s", dir_node->full_disk_path, de->d_name);
        struct stat st;
        if (stat(child_path, &st) != 0) continue;

        if (S_ISDIR(st.st_mode)) {
            build_node_t *sub = create_build_node(de->d_name, child_path, true, 0);
            if (sub) {
                add_build_child(dir_node, sub);
                scan_source_folder(sub, total_files, depth + 1);
            }
        } else if (S_ISREG(st.st_mode)) {
            if ((uint64_t)st.st_size <= 0xFFFFFFFFULL) {
                build_node_t *fnode = create_build_node(de->d_name, child_path, false, (uint32_t)st.st_size);
                if (fnode) {
                    add_build_child(dir_node, fnode);
                    (*total_files)++;
                }
            }
        }
    }
    closedir(dp);
}

static int32_t build_balanced_bst(build_node_t **sorted, int32_t lo, int32_t hi, int32_t *preorder, uint32_t *pre_count) {
    if (lo > hi) return -1;
    int32_t mid = (lo + hi) / 2;
    preorder[(*pre_count)++] = mid;
    sorted[mid]->left_idx = build_balanced_bst(sorted, lo, mid - 1, preorder, pre_count);
    sorted[mid]->right_idx = build_balanced_bst(sorted, mid + 1, hi, preorder, pre_count);
    return mid;
}

static void layout_directory_table(build_node_t *dir_node, uint32_t *next_sector) {
    if (dir_node->child_count == 0) {
        dir_node->start_sector = 0;
        dir_node->size_bytes = 0;
        return;
    }

    qsort(dir_node->children, dir_node->child_count, sizeof(build_node_t *), cmp_build_node_ptr);

    int32_t *preorder = (int32_t *)malloc(dir_node->child_count * sizeof(int32_t));
    if (!preorder) return;
    uint32_t pre_count = 0;
    build_balanced_bst(dir_node->children, 0, (int32_t)dir_node->child_count - 1, preorder, &pre_count);

    /* Calculate sector-aligned record offsets */
    uint32_t cursor = 0;
    for (uint32_t i = 0; i < pre_count; i++) {
        build_node_t *c = dir_node->children[preorder[i]];
        size_t nlen = strlen(c->name);
        if (nlen > 255) nlen = 255;
        uint32_t rec_len = (uint32_t)((14 + nlen + 3) & ~3U);
        uint32_t rem_in_sector = (uint32_t)(XDVDFS_SECTOR_SIZE - (cursor % XDVDFS_SECTOR_SIZE));
        if (rec_len > rem_in_sector) {
            cursor += rem_in_sector;
        }
        c->record_offset = cursor;
        cursor += rec_len;
    }

    uint32_t padded_size = (uint32_t)(((cursor + XDVDFS_SECTOR_SIZE - 1) / XDVDFS_SECTOR_SIZE) * XDVDFS_SECTOR_SIZE);
    if (padded_size == 0) padded_size = (uint32_t)XDVDFS_SECTOR_SIZE;

    dir_node->start_sector = *next_sector;
    dir_node->size_bytes = padded_size;
    dir_node->dir_table_size = padded_size;
    *next_sector += padded_size / (uint32_t)XDVDFS_SECTOR_SIZE;

    /* Recursively allocate child directories and files */
    for (uint32_t i = 0; i < dir_node->child_count; i++) {
        build_node_t *c = dir_node->children[i];
        if (c->is_directory) {
            layout_directory_table(c, next_sector);
        } else {
            if (c->size_bytes == 0) {
                c->start_sector = 0;
            } else {
                c->start_sector = *next_sector;
                uint32_t sectors = (uint32_t)(((uint64_t)c->size_bytes + XDVDFS_SECTOR_SIZE - 1) / XDVDFS_SECTOR_SIZE);
                *next_sector += sectors;
            }
        }
    }

    /* Serialize the directory table now that all child sectors/sizes are assigned */
    uint8_t *buf = (uint8_t *)malloc(padded_size);
    if (buf) {
        memset(buf, 0xFF, padded_size);
        for (uint32_t i = 0; i < pre_count; i++) {
            build_node_t *c = dir_node->children[preorder[i]];
            uint32_t off = c->record_offset;
            uint16_t left_w = (c->left_idx >= 0) ? (uint16_t)(dir_node->children[c->left_idx]->record_offset / 4) : 0;
            uint16_t right_w = (c->right_idx >= 0) ? (uint16_t)(dir_node->children[c->right_idx]->record_offset / 4) : 0;
            size_t nlen = strlen(c->name);
            if (nlen > 255) nlen = 255;

            write_le16(buf + off, left_w);
            write_le16(buf + off + 2, right_w);
            write_le32(buf + off + 4, c->start_sector);
            write_le32(buf + off + 8, c->size_bytes);
            buf[off + 12] = c->is_directory ? XDVDFS_ATTR_DIR : XDVDFS_ATTR_NORMAL;
            buf[off + 13] = (uint8_t)nlen;
            memcpy(buf + off + 14, c->name, nlen);
        }
        dir_node->dir_table_buf = buf;
    }

    free(preorder);
}

static int write_build_tree_data(
    FILE *out_fp,
    build_node_t *node,
    bool patch_xbe,
    uint8_t *io_buf,
    size_t io_buf_size,
    uint32_t *written_files,
    uint32_t total_files,
    xiso_progress_cb progress_cb,
    void *user_data
) {
    if (node->is_directory && node->dir_table_buf && node->dir_table_size > 0) {
        if (fseeko(out_fp, (off_t)((uint64_t)node->start_sector * XDVDFS_SECTOR_SIZE), SEEK_SET) != 0) return -1;
        if (fwrite(node->dir_table_buf, 1, node->dir_table_size, out_fp) != node->dir_table_size) return -2;
    }

    for (uint32_t i = 0; i < node->child_count; i++) {
        build_node_t *c = node->children[i];
        if (c->is_directory) {
            int res = write_build_tree_data(out_fp, c, patch_xbe, io_buf, io_buf_size, written_files, total_files, progress_cb, user_data);
            if (res != 0) return res;
        } else {
            (*written_files)++;
            if (progress_cb) {
                progress_cb(c->name, *written_files, total_files, user_data);
            }
            if (c->size_bytes == 0) continue;

            FILE *in_fp = fopen(c->full_disk_path, "rb");
            if (!in_fp) return -3;
            if (fseeko(out_fp, (off_t)((uint64_t)c->start_sector * XDVDFS_SECTOR_SIZE), SEEK_SET) != 0) {
                fclose(in_fp);
                return -4;
            }

            bool is_xbe = false;
            size_t nlen = strlen(c->name);
            if (patch_xbe && nlen >= 4 && strcasecmp(c->name + nlen - 4, ".xbe") == 0) {
                is_xbe = true;
            }

            uint32_t remaining = c->size_bytes;
            bool first = true;
            while (remaining > 0) {
                size_t chunk = remaining < io_buf_size ? remaining : io_buf_size;
                size_t r = fread(io_buf, 1, chunk, in_fp);
                if (r == 0) break;
                if (first && is_xbe) {
                    patch_xbe_header_if_needed(io_buf, r);
                    first = false;
                }
                if (fwrite(io_buf, 1, r, out_fp) != r) {
                    fclose(in_fp);
                    return -5;
                }
                remaining -= (uint32_t)r;
            }
            fclose(in_fp);

            /* Pad file to 2048-byte sector boundary */
            uint32_t mod = c->size_bytes % (uint32_t)XDVDFS_SECTOR_SIZE;
            if (mod != 0) {
                size_t pad = (size_t)(XDVDFS_SECTOR_SIZE - mod);
                memset(io_buf, 0, pad);
                fwrite(io_buf, 1, pad, out_fp);
            }
        }
    }
    return 0;
}

int xiso_create_from_folder(
    const char *src_dir,
    const char *dest_iso_path,
    bool patch_xbe,
    xiso_progress_cb progress_cb,
    void *user_data
) {
    if (!src_dir || !dest_iso_path) return -1;

    build_node_t *root = create_build_node("/", src_dir, true, 0);
    if (!root) return -2;

    uint32_t total_files = 0;
    scan_source_folder(root, &total_files, 0);
    if (root->child_count == 0) {
        free_build_tree(root);
        return -3;
    }

    uint32_t next_sector = 33; /* Sectors 0..31 empty, Sector 32 = Volume Descriptor */
    layout_directory_table(root, &next_sector);

    FILE *out_fp = fopen(dest_iso_path, "wb");
    if (!out_fp) {
        free_build_tree(root);
        return -4;
    }

    /* Write Sectors 0..31 (64 KB zero header) */
    uint8_t zero_sector[XDVDFS_SECTOR_SIZE];
    memset(zero_sector, 0, sizeof(zero_sector));
    for (int s = 0; s < 32; s++) {
        fwrite(zero_sector, 1, sizeof(zero_sector), out_fp);
    }

    /* Write Sector 32: XDVDFS Volume Descriptor */
    uint8_t vd[XDVDFS_SECTOR_SIZE];
    memset(vd, 0, sizeof(vd));
    memcpy(vd, XDVDFS_MAGIC, 20);
    write_le32(vd + 0x14, root->start_sector);
    write_le32(vd + 0x18, root->size_bytes);
    uint64_t filetime = ((uint64_t)time(NULL) + 11644473600ULL) * 10000000ULL;
    write_le64(vd + 0x1C, filetime);
    memcpy(vd + 0x7EC, XDVDFS_MAGIC, 20);
    fwrite(vd, 1, sizeof(vd), out_fp);

    /* Stream all directory tables & file payloads */
    size_t io_buf_size = 1024 * 1024;
    uint8_t *io_buf = (uint8_t *)malloc(io_buf_size);
    if (!io_buf) {
        fclose(out_fp);
        free_build_tree(root);
        return -5;
    }

    uint32_t written_files = 0;
    int res = write_build_tree_data(out_fp, root, patch_xbe, io_buf, io_buf_size, &written_files, total_files, progress_cb, user_data);

    /* Ensure final image extends to full allocated sector count */
    if (res == 0) {
        uint64_t target_size = (uint64_t)next_sector * XDVDFS_SECTOR_SIZE;
        fseeko(out_fp, 0, SEEK_END);
        off_t cur_end = ftello(out_fp);
        if (cur_end >= 0 && (uint64_t)cur_end < target_size) {
            fseeko(out_fp, (off_t)(target_size - 1), SEEK_SET);
            uint8_t z = 0;
            fwrite(&z, 1, 1, out_fp);
        }
    }

    free(io_buf);
    fclose(out_fp);
    free_build_tree(root);
    return res;
}

/* ============================================================================
 * XBOX 360 USB DIRECTORY EXPLORER (REVEALS HIDDEN FAT32 Content/ & Xbox360/)
 * + STFS METADATA ANNOTATOR (GOD / INSTALLED DISC / DLC / XBLA / TITLE UPDATE)
 * + DIRECT STREAMING FILE / FOLDER DOWNLOADER TO IPHONE
 * ============================================================================ */

static const char *xbox360_content_type_label(uint32_t ct) {
    switch (ct) {
        case 0x00007000U: return "Games on Demand";
        case 0x00004000U: return "Installed Disc";
        case 0x00005000U: return "Xbox Original";
        case 0x00000002U: return "DLC / Add-On";
        case 0x000B0000U: return "Title Update";
        case 0x000D0000U: return "Xbox Live Arcade";
        case 0x00000001U: return "Saved Game";
        case 0x00080000U: return "Game Demo";
        case 0x00030000U: return "Theme";
        case 0x00020000U: return "Gamer Picture";
        case 0x00090000U: return "Video";
        case 0x00010000U: return "Profile";
        case 0x00009000U: return "Avatar Item";
        default:          return "Xbox 360 Package";
    }
}

static bool is_hex_string_len(const char *s, size_t expected_len) {
    if (strlen(s) != expected_len) return false;
    for (size_t i = 0; i < expected_len; i++) {
        if (!isxdigit((unsigned char)s[i])) return false;
    }
    return true;
}

static void annotate_xbox360_folder_name(const char *name, xiso_usb_item_t *item) {
    if (strcasecmp(name, "Content") == 0) {
        snprintf(item->category_label, sizeof(item->category_label), "Xbox 360 Content");
    } else if (strcasecmp(name, "Xbox360") == 0) {
        snprintf(item->category_label, sizeof(item->category_label), "Xbox 360 Storage");
    } else if (strcasecmp(name, "0000000000000000") == 0) {
        snprintf(item->category_label, sizeof(item->category_label), "Shared / Public Content");
    } else if (strcasecmp(name, "00007000") == 0) {
        item->content_type = 0x00007000U;
        snprintf(item->category_label, sizeof(item->category_label), "Games on Demand (XISO)");
    } else if (strcasecmp(name, "00004000") == 0) {
        item->content_type = 0x00004000U;
        snprintf(item->category_label, sizeof(item->category_label), "Installed Disc (XISO)");
    } else if (strcasecmp(name, "00005000") == 0) {
        item->content_type = 0x00005000U;
        snprintf(item->category_label, sizeof(item->category_label), "Xbox Original (XISO)");
    } else if (strcasecmp(name, "00000002") == 0) {
        item->content_type = 0x00000002U;
        snprintf(item->category_label, sizeof(item->category_label), "DLC / Add-Ons");
    } else if (strcasecmp(name, "000B0000") == 0) {
        item->content_type = 0x000B0000U;
        snprintf(item->category_label, sizeof(item->category_label), "Title Updates");
    } else if (strcasecmp(name, "000D0000") == 0) {
        item->content_type = 0x000D0000U;
        snprintf(item->category_label, sizeof(item->category_label), "Xbox Live Arcade");
    } else if (strcasecmp(name, "00000001") == 0) {
        item->content_type = 0x00000001U;
        snprintf(item->category_label, sizeof(item->category_label), "Saved Games");
    } else if (strcasecmp(name, "00080000") == 0) {
        item->content_type = 0x00080000U;
        snprintf(item->category_label, sizeof(item->category_label), "Game Demos");
    } else if (strcasecmp(name, "00030000") == 0) {
        item->content_type = 0x00030000U;
        snprintf(item->category_label, sizeof(item->category_label), "Themes");
    } else if (strcasecmp(name, "00020000") == 0) {
        item->content_type = 0x00020000U;
        snprintf(item->category_label, sizeof(item->category_label), "Gamer Pictures");
    } else if (strcasecmp(name, "00090000") == 0) {
        item->content_type = 0x00090000U;
        snprintf(item->category_label, sizeof(item->category_label), "Videos");
    } else if (strcasecmp(name, "FFFE07D1") == 0) {
        snprintf(item->category_label, sizeof(item->category_label), "Xbox 360 System");
    } else if (is_hex_string_len(name, 16) && (name[0] == 'E' || name[0] == 'e')) {
        snprintf(item->category_label, sizeof(item->category_label), "Xbox Profile");
    } else if (is_hex_string_len(name, 8)) {
        snprintf(item->title_id, sizeof(item->title_id), "%s", name);
        for (size_t i = 0; item->title_id[i]; i++) {
            item->title_id[i] = (char)toupper((unsigned char)item->title_id[i]);
        }
        snprintf(item->category_label, sizeof(item->category_label), "Game Title Folder");
    }
}

static bool peek_stfs_file_metadata(
    const char *file_path,
    char *out_title,
    size_t out_title_size,
    char *out_title_id,
    size_t out_tid_size,
    uint32_t *out_content_type
) {
    FILE *fp = fopen(file_path, "rb");
    if (!fp) return false;
    uint8_t hdr[0x2000];
    size_t r = fread(hdr, 1, sizeof(hdr), fp);
    fclose(fp);

    if (r < 0x500) return false;
    if (memcmp(hdr, "LIVE", 4) != 0 && memcmp(hdr, "PIRS", 4) != 0 && memcmp(hdr, "CON ", 4) != 0) {
        return false;
    }

    if (out_content_type) {
        *out_content_type = read_be32(hdr + 0x344);
    }
    if (out_title_id && out_tid_size >= 9) {
        uint32_t tid = read_be32(hdr + 0x360);
        if (tid != 0) {
            snprintf(out_title_id, out_tid_size, "%08X", tid);
        }
    }
    if (out_title && out_title_size > 1) {
        out_title[0] = '\0';
        decode_utf16be_to_utf8(hdr + 0x411, 64, out_title, out_title_size);
        if (out_title[0] == '\0' && r >= 0x1711) {
            decode_utf16be_to_utf8(hdr + 0x1691, 64, out_title, out_title_size);
        }
    }
    return true;
}

/* Quick bounded peek inside a TitleID folder (e.g. 4D5307E6) to resolve its human game title */
static void resolve_title_id_folder_name(const char *title_dir_path, char *out_title, size_t out_title_size) {
    static const char *SUBS[] = { "00007000", "00004000", "00005000", "000D0000", "00000002", "00080000", "000B0000", "00000001" };
    for (size_t s = 0; s < sizeof(SUBS) / sizeof(SUBS[0]); s++) {
        char sub_path[1280];
        snprintf(sub_path, sizeof(sub_path), "%s/%s", title_dir_path, SUBS[s]);
        DIR *dp = opendir(sub_path);
        if (!dp) continue;
        struct dirent *de;
        int checked = 0;
        while ((de = readdir(dp)) != NULL && checked < 6) {
            if (de->d_name[0] == '.') continue;
            char fpath[1536];
            snprintf(fpath, sizeof(fpath), "%s/%s", sub_path, de->d_name);
            struct stat st;
            if (stat(fpath, &st) == 0 && S_ISREG(st.st_mode) && st.st_size >= 0x500) {
                checked++;
                /* Prefer title_name (0x1691) for game folder so DLC display name doesn't override game title */
                FILE *fp = fopen(fpath, "rb");
                if (fp) {
                    uint8_t hdr[0x2000];
                    size_t r = fread(hdr, 1, sizeof(hdr), fp);
                    fclose(fp);
                    if (r >= 0x500 && (memcmp(hdr, "LIVE", 4) == 0 || memcmp(hdr, "PIRS", 4) == 0 || memcmp(hdr, "CON ", 4) == 0)) {
                        if (r >= 0x1711) {
                            decode_utf16be_to_utf8(hdr + 0x1691, 64, out_title, out_title_size);
                        }
                        if (out_title[0] == '\0') {
                            decode_utf16be_to_utf8(hdr + 0x411, 64, out_title, out_title_size);
                        }
                        if (out_title[0] != '\0') {
                            closedir(dp);
                            return;
                        }
                    }
                }
            }
        }
        closedir(dp);
    }
}

int xiso_read_usb_label(
    const char *usb_root_path,
    char *out_label,
    size_t out_label_size
) {
    if (!usb_root_path || !out_label || out_label_size == 0) return -1;
    out_label[0] = '\0';

    static const char *NAMES[] = { "name.txt", "NAME.TXT", "Name.txt" };
    FILE *fp = NULL;
    for (size_t i = 0; i < 3; i++) {
        char p[1280];
        snprintf(p, sizeof(p), "%s/%s", usb_root_path, NAMES[i]);
        fp = fopen(p, "rb");
        if (fp) break;
    }
    if (!fp) return -2;

    uint8_t buf[256];
    size_t r = fread(buf, 1, sizeof(buf), fp);
    fclose(fp);
    if (r == 0) return -3;

    /* UTF-16BE with BOM (standard Xbox 360 name.txt!) */
    if (r >= 4 && buf[0] == 0xFE && buf[1] == 0xFF) {
        decode_utf16be_to_utf8(buf + 2, (r - 2) / 2, out_label, out_label_size);
        return out_label[0] ? 0 : -4;
    }
    /* UTF-16LE with BOM */
    if (r >= 4 && buf[0] == 0xFF && buf[1] == 0xFE) {
        size_t out = 0;
        for (size_t i = 2; i + 1 < r && out + 1 < out_label_size; i += 2) {
            uint16_t ch = read_le16(buf + i);
            if (ch == 0) break;
            if (ch >= 0x20 && ch < 0x80) out_label[out++] = (char)ch;
        }
        out_label[out] = '\0';
        return out_label[0] ? 0 : -4;
    }
    /* Plain UTF-8 / ASCII */
    size_t copy = r < out_label_size - 1 ? r : out_label_size - 1;
    memcpy(out_label, buf, copy);
    out_label[copy] = '\0';
    while (copy > 0 && (out_label[copy - 1] == '\r' || out_label[copy - 1] == '\n' || out_label[copy - 1] == ' ')) {
        out_label[--copy] = '\0';
    }
    return out_label[0] ? 0 : -4;
}

static bool is_system_junk_name(const char *name) {
    if (strcmp(name, ".") == 0 || strcmp(name, "..") == 0) return true;
    if (strcmp(name, ".DS_Store") == 0 || strcmp(name, ".Spotlight-V100") == 0 ||
        strcmp(name, ".Trashes") == 0 || strcmp(name, ".fseventsd") == 0 ||
        strcmp(name, ".TemporaryItems") == 0 || strcmp(name, "__MACOSX") == 0 ||
        strcmp(name, "System Volume Information") == 0) {
        return true;
    }
    if (name[0] == '.' && name[1] == '_') return true;
    return false;
}

static void populate_usb_item(const char *dir_path, const char *name, xiso_usb_item_t *item) {
    memset(item, 0, sizeof(*item));
    snprintf(item->name, sizeof(item->name), "%s", name);

    size_t dlen = strlen(dir_path);
    if (dlen > 0 && dir_path[dlen - 1] == '/') {
        snprintf(item->full_path, sizeof(item->full_path), "%s%s", dir_path, name);
    } else {
        snprintf(item->full_path, sizeof(item->full_path), "%s/%s", dir_path, name);
    }

    struct stat st;
    if (stat(item->full_path, &st) != 0) return;

    item->is_directory = S_ISDIR(st.st_mode);
    item->size_bytes = item->is_directory ? 0 : (uint64_t)st.st_size;
#ifdef UF_HIDDEN
    item->is_hidden = ((st.st_flags & UF_HIDDEN) != 0) || (name[0] == '.');
#else
    item->is_hidden = (name[0] == '.');
#endif

    if (item->is_directory) {
        annotate_xbox360_folder_name(name, item);

        /* Check if this folder directly contains Data0000 (SVOD / GOD data folder!) */
        char c0[1200];
        if (find_god_chunk_path(item->full_path, 0, c0, sizeof(c0))) {
            item->is_god_data_dir = true;
            snprintf(item->god_data_path, sizeof(item->god_data_path), "%s", item->full_path);

            uint32_t idx = 0;
            uint64_t sum = 0;
            char cp[1200];
            while (idx < 1000 && find_god_chunk_path(item->full_path, idx, cp, sizeof(cp))) {
                struct stat cst;
                if (stat(cp, &cst) == 0) sum += (uint64_t)cst.st_size;
                idx++;
            }
            item->god_chunk_count = idx;
            item->size_bytes = sum;

            /* Try sibling STFS header (strip .data) */
            size_t flen = strlen(item->full_path);
            if (flen > 5 && strcasecmp(item->full_path + flen - 5, ".data") == 0) {
                char hdr_p[1024];
                size_t clen = flen - 5;
                if (clen >= sizeof(hdr_p)) clen = sizeof(hdr_p) - 1;
                memcpy(hdr_p, item->full_path, clen);
                hdr_p[clen] = '\0';
                peek_stfs_file_metadata(hdr_p, item->display_title, sizeof(item->display_title),
                                        item->title_id, sizeof(item->title_id), &item->content_type);
            }
            snprintf(item->category_label, sizeof(item->category_label),
                     item->content_type ? xbox360_content_type_label(item->content_type) : "SVOD Data (XISO)");
        } else if (is_hex_string_len(name, 8) &&
                   strcasecmp(name, "00007000") != 0 && strcasecmp(name, "00004000") != 0 &&
                   strcasecmp(name, "00005000") != 0 && strcasecmp(name, "00000002") != 0 &&
                   strcasecmp(name, "000B0000") != 0 && strcasecmp(name, "000D0000") != 0 &&
                   strcasecmp(name, "00000001") != 0 && strcasecmp(name, "00080000") != 0 &&
                   strcasecmp(name, "00030000") != 0 && strcasecmp(name, "00020000") != 0 &&
                   strcasecmp(name, "00090000") != 0 && strcasecmp(name, "FFFE07D1") != 0) {
            /* Resolve actual game name for 8-hex TitleID folders! */
            resolve_title_id_folder_name(item->full_path, item->display_title, sizeof(item->display_title));
        }
    } else {
        /* Regular file: peek STFS header (LIVE/PIRS/CON) if >= 0x500 bytes */
        if (item->size_bytes >= 0x500) {
            if (peek_stfs_file_metadata(item->full_path, item->display_title, sizeof(item->display_title),
                                        item->title_id, sizeof(item->title_id), &item->content_type)) {
                snprintf(item->category_label, sizeof(item->category_label), "%s",
                         xbox360_content_type_label(item->content_type));

                /* Check if a sibling <file>.data directory with Data0000 exists */
                char sib_data[1280];
                snprintf(sib_data, sizeof(sib_data), "%s.data", item->full_path);
                char c0[1400];
                if (find_god_chunk_path(sib_data, 0, c0, sizeof(c0))) {
                    item->has_sibling_god_data = true;
                    snprintf(item->god_data_path, sizeof(item->god_data_path), "%s", sib_data);
                    uint32_t idx = 0;
                    uint64_t sum = 0;
                    char cp[1400];
                    while (idx < 1000 && find_god_chunk_path(sib_data, idx, cp, sizeof(cp))) {
                        struct stat cst;
                        if (stat(cp, &cst) == 0) sum += (uint64_t)cst.st_size;
                        idx++;
                    }
                    item->god_chunk_count = idx;
                    item->size_bytes += sum;
                }
            }
        }
    }
}

static int cmp_usb_item(const void *pa, const void *pb) {
    const xiso_usb_item_t *a = (const xiso_usb_item_t *)pa;
    const xiso_usb_item_t *b = (const xiso_usb_item_t *)pb;
    if (a->is_directory != b->is_directory) {
        return a->is_directory ? -1 : 1;
    }
    /* Bubble Xbox 360 Content folder to the top! */
    bool a_content = (strcasecmp(a->name, "Content") == 0);
    bool b_content = (strcasecmp(b->name, "Content") == 0);
    if (a_content != b_content) return a_content ? -1 : 1;
    return strcasecmp(a->name, b->name);
}

static int g_last_posix_errno = 0;

int xiso_get_last_errno(void) {
    return g_last_posix_errno;
}

int xiso_probe_path(const char *path, bool *out_is_dir, int *out_errno) {
    if (out_is_dir) *out_is_dir = false;
    if (out_errno) *out_errno = 0;
    if (!path) {
        if (out_errno) *out_errno = EINVAL;
        return -1;
    }
    errno = 0;
    struct stat st;
    if (stat(path, &st) == 0) {
        if (out_is_dir) *out_is_dir = S_ISDIR(st.st_mode);
        return 0;
    }
    if (out_errno) *out_errno = errno;
    return -1;
}

int xiso_list_usb_directory(
    const char *dir_path,
    xiso_usb_item_t *out_items,
    uint32_t max_items,
    uint32_t *out_count
) {
    if (!dir_path || !out_items || !out_count) {
        g_last_posix_errno = EINVAL;
        return -1;
    }
    *out_count = 0;
    g_last_posix_errno = 0;

    errno = 0;
    DIR *dp = opendir(dir_path);
    if (!dp) {
        g_last_posix_errno = errno;
        return -2;
    }

    bool saw_content = false;
    bool saw_xbox360 = false;

    struct dirent *de;
    while ((de = readdir(dp)) != NULL && *out_count < max_items) {
        if (is_system_junk_name(de->d_name)) continue;

        if (strcasecmp(de->d_name, "Content") == 0) saw_content = true;
        if (strcasecmp(de->d_name, "Xbox360") == 0) saw_xbox360 = true;

        xiso_usb_item_t *item = &out_items[*out_count];
        populate_usb_item(dir_path, de->d_name, item);
        if (item->full_path[0] != '\0') {
            (*out_count)++;
        }
    }
    closedir(dp);

    /* Explicit defensive probe for FAT32 hidden Content/ and Xbox360/ folders in case OS hid them */
    if (!saw_content && *out_count < max_items) {
        const char *content_names[3] = { "Content", "CONTENT", "content" };
        for (int i = 0; i < 3; i++) {
            char probe_path[1280];
            snprintf(probe_path, sizeof(probe_path), "%s/%s", dir_path, content_names[i]);
            struct stat st;
            if (stat(probe_path, &st) == 0 && S_ISDIR(st.st_mode)) {
                xiso_usb_item_t *item = &out_items[*out_count];
                populate_usb_item(dir_path, content_names[i], item);
                item->is_hidden = true;
                (*out_count)++;
                break;
            }
        }
    }
    if (!saw_xbox360 && *out_count < max_items) {
        const char *xb_names[2] = { "Xbox360", "XBOX360" };
        for (int i = 0; i < 2; i++) {
            char probe_path[1280];
            snprintf(probe_path, sizeof(probe_path), "%s/%s", dir_path, xb_names[i]);
            struct stat st;
            if (stat(probe_path, &st) == 0 && S_ISDIR(st.st_mode)) {
                xiso_usb_item_t *item = &out_items[*out_count];
                populate_usb_item(dir_path, xb_names[i], item);
                item->is_hidden = true;
                (*out_count)++;
                break;
            }
        }
    }

    if (*out_count > 1) {
        qsort(out_items, *out_count, sizeof(xiso_usb_item_t), cmp_usb_item);
    }

    return 0;
}

static void count_files_for_copy(const char *path, uint32_t *total_files, int depth) {
    if (depth > 24) return;
    struct stat st;
    if (stat(path, &st) != 0) return;
    if (S_ISREG(st.st_mode)) {
        (*total_files)++;
        return;
    }
    if (!S_ISDIR(st.st_mode)) return;
    DIR *dp = opendir(path);
    if (!dp) return;
    struct dirent *de;
    while ((de = readdir(dp)) != NULL) {
        if (is_system_junk_name(de->d_name)) continue;
        char child[1280];
        snprintf(child, sizeof(child), "%s/%s", path, de->d_name);
        count_files_for_copy(child, total_files, depth + 1);
    }
    closedir(dp);
}

static int copy_single_file_streaming(const char *src, const char *dst, uint8_t *buf, size_t buf_size) {
    FILE *in_fp = fopen(src, "rb");
    if (!in_fp) return -1;
    FILE *out_fp = fopen(dst, "wb");
    if (!out_fp) {
        fclose(in_fp);
        return -2;
    }
    size_t r;
    while ((r = fread(buf, 1, buf_size, in_fp)) > 0) {
        if (fwrite(buf, 1, r, out_fp) != r) {
            fclose(in_fp);
            fclose(out_fp);
            return -3;
        }
    }
    fclose(in_fp);
    fclose(out_fp);
    return 0;
}

static int copy_recursive_internal(
    const char *src_path,
    const char *dest_path,
    uint8_t *buf,
    size_t buf_size,
    uint32_t *copied_files,
    uint32_t total_files,
    xiso_progress_cb progress_cb,
    void *user_data,
    int depth
) {
    if (depth > 24) return 0;
    struct stat st;
    if (stat(src_path, &st) != 0) return -1;

    if (S_ISREG(st.st_mode)) {
        (*copied_files)++;
        if (progress_cb) {
            const char *base = strrchr(src_path, '/');
            progress_cb(base ? base + 1 : src_path, *copied_files, total_files, user_data);
        }
        return copy_single_file_streaming(src_path, dest_path, buf, buf_size);
    }

    if (S_ISDIR(st.st_mode)) {
        mkdir_recursive(dest_path);
        DIR *dp = opendir(src_path);
        if (!dp) return -2;
        struct dirent *de;
        while ((de = readdir(dp)) != NULL) {
            if (is_system_junk_name(de->d_name)) continue;
            char child_src[1280];
            char child_dst[1280];
            snprintf(child_src, sizeof(child_src), "%s/%s", src_path, de->d_name);
            snprintf(child_dst, sizeof(child_dst), "%s/%s", dest_path, de->d_name);
            int rc = copy_recursive_internal(child_src, child_dst, buf, buf_size,
                                             copied_files, total_files, progress_cb, user_data, depth + 1);
            if (rc != 0) {
                closedir(dp);
                return rc;
            }
        }
        closedir(dp);
    }
    return 0;
}

int xiso_copy_usb_item_to_local(
    const char *src_path,
    const char *dest_path,
    xiso_progress_cb progress_cb,
    void *user_data
) {
    if (!src_path || !dest_path) return -1;
    uint32_t total_files = 0;
    count_files_for_copy(src_path, &total_files, 0);
    if (total_files == 0) total_files = 1;

    size_t buf_size = 1024 * 1024;
    uint8_t *buf = (uint8_t *)malloc(buf_size);
    if (!buf) return -2;

    uint32_t copied = 0;
    int res = copy_recursive_internal(src_path, dest_path, buf, buf_size, &copied, total_files, progress_cb, user_data, 0);
    free(buf);
    return res;
}

/* =========================================================================
 * Streaming ZIP & ZIP64 Extractor (supports >4GB Xbox 360 Content.zip
 * created by Apple Files.app "Compress" with data descriptors + ZIP64)
 * ========================================================================= */

static bool zip_is_safe_rel_path(const char *rel) {
    if (!rel || rel[0] == '\0' || rel[0] == '/') return false;
    if (strncmp(rel, "__MACOSX/", 9) == 0 || strcmp(rel, "__MACOSX") == 0) return false;
    const char *p = rel;
    while (*p) {
        if (p[0] == '.' && p[1] == '.' && (p[2] == '/' || p[2] == '\0')) {
            return false;
        }
        const char *slash = strchr(p, '/');
        if (!slash) break;
        p = slash + 1;
    }
    /* Skip AppleDouble resource fork files (._*) */
    const char *base = strrchr(rel, '/');
    const char *fname = base ? base + 1 : rel;
    if ((fname[0] == '.' && fname[1] == '_') || strcmp(fname, ".DS_Store") == 0) {
        return false;
    }
    return true;
}

int xiso_extract_zip(
    const char *zip_path,
    const char *dest_dir,
    xiso_progress_cb progress_cb,
    void *user_data
) {
    if (!zip_path || !dest_dir) return -1;

    FILE *fp = fopen(zip_path, "rb");
    if (!fp) {
        g_last_posix_errno = errno;
        return -2;
    }

    if (fseeko(fp, 0, SEEK_END) != 0) {
        fclose(fp);
        return -3;
    }
    off_t file_size_off = ftello(fp);
    if (file_size_off < 22) {
        fclose(fp);
        return -4;
    }
    uint64_t file_size = (uint64_t)file_size_off;

    /* 1. Locate End of Central Directory (EOCD: 0x06054b50) in last <= 65557 bytes */
    uint64_t search_len = file_size < 65557ULL ? file_size : 65557ULL;
    uint64_t search_start = file_size - search_len;
    uint8_t *tail = (uint8_t *)malloc((size_t)search_len);
    if (!tail) {
        fclose(fp);
        return -5;
    }
    if (fseeko(fp, (off_t)search_start, SEEK_SET) != 0 ||
        fread(tail, 1, (size_t)search_len, fp) != (size_t)search_len) {
        free(tail);
        fclose(fp);
        return -6;
    }

    int64_t eocd_rel = -1;
    for (int64_t i = (int64_t)search_len - 22; i >= 0; i--) {
        if (tail[i] == 0x50 && tail[i + 1] == 0x4B && tail[i + 2] == 0x05 && tail[i + 3] == 0x06) {
            uint16_t comment_len = read_le16(tail + i + 20);
            if ((uint64_t)(i + 22 + comment_len) == search_len) {
                eocd_rel = i;
                break;
            }
        }
    }
    if (eocd_rel < 0) {
        free(tail);
        fclose(fp);
        return -7; /* Not a valid ZIP file */
    }

    uint64_t eocd_pos = search_start + (uint64_t)eocd_rel;
    uint64_t total_entries = read_le16(tail + eocd_rel + 10);
    uint64_t cd_size = read_le32(tail + eocd_rel + 12);
    uint64_t cd_offset = read_le32(tail + eocd_rel + 16);
    free(tail);

    /* 2. Check for ZIP64 EOCD Locator (20 bytes right before EOCD: 0x07064b50) */
    if (eocd_pos >= 20) {
        uint8_t loc[20];
        if (fseeko(fp, (off_t)(eocd_pos - 20), SEEK_SET) == 0 && fread(loc, 1, 20, fp) == 20) {
            if (read_le32(loc) == 0x07064b50U) {
                uint64_t z64_eocd_offset = read_le64(loc + 8);
                uint8_t z64[56];
                if (z64_eocd_offset + 56 <= file_size &&
                    fseeko(fp, (off_t)z64_eocd_offset, SEEK_SET) == 0 &&
                    fread(z64, 1, 56, fp) == 56 &&
                    read_le32(z64) == 0x06064b50U) {
                    total_entries = read_le64(z64 + 32);
                    cd_size = read_le64(z64 + 40);
                    cd_offset = read_le64(z64 + 48);
                }
            }
        }
    }

    if (cd_offset > file_size || cd_size > file_size - cd_offset || cd_size > 256ULL * 1024ULL * 1024ULL) {
        fclose(fp);
        return -8;
    }

    uint8_t *cd_buf = (uint8_t *)malloc((size_t)cd_size);
    if (!cd_buf) {
        fclose(fp);
        return -9;
    }
    if (fseeko(fp, (off_t)cd_offset, SEEK_SET) != 0 ||
        fread(cd_buf, 1, (size_t)cd_size, fp) != (size_t)cd_size) {
        free(cd_buf);
        fclose(fp);
        return -10;
    }

    mkdir_recursive(dest_dir);

    const size_t IO_CHUNK = 256 * 1024;
    uint8_t *in_buf = (uint8_t *)malloc(IO_CHUNK);
    uint8_t *out_buf = (uint8_t *)malloc(IO_CHUNK);
    if (!in_buf || !out_buf) {
        free(in_buf);
        free(out_buf);
        free(cd_buf);
        fclose(fp);
        return -11;
    }

    uint64_t pos = 0;
    uint32_t entry_idx = 0;
    uint32_t total_u32 = total_entries > 0xFFFFFFFFULL ? 0xFFFFFFFFU : (uint32_t)(total_entries ? total_entries : 1);
    int rc = 0;

    while (pos + 46 <= cd_size && entry_idx < total_entries) {
        if (read_le32(cd_buf + pos) != 0x02014b50U) {
            rc = -12;
            break;
        }
        uint16_t method = read_le16(cd_buf + pos + 10);
        uint64_t comp_size = read_le32(cd_buf + pos + 20);
        uint64_t uncomp_size = read_le32(cd_buf + pos + 24);
        uint16_t name_len = read_le16(cd_buf + pos + 28);
        uint16_t extra_len = read_le16(cd_buf + pos + 30);
        uint16_t comment_len = read_le16(cd_buf + pos + 32);
        uint64_t local_hdr_offset = read_le32(cd_buf + pos + 42);

        if (pos + 46 + name_len + extra_len + comment_len > cd_size) {
            rc = -13;
            break;
        }

        char rel_name[1024];
        size_t copy_n = name_len < sizeof(rel_name) - 1 ? name_len : sizeof(rel_name) - 1;
        memcpy(rel_name, cd_buf + pos + 46, copy_n);
        rel_name[copy_n] = '\0';
        for (size_t k = 0; k < copy_n; k++) {
            if (rel_name[k] == '\\') rel_name[k] = '/';
        }

        /* Parse ZIP64 Extra Field (Header ID 0x0001) if any 32-bit field is 0xFFFFFFFF */
        if (uncomp_size == 0xFFFFFFFFULL || comp_size == 0xFFFFFFFFULL || local_hdr_offset == 0xFFFFFFFFULL) {
            const uint8_t *ex = cd_buf + pos + 46 + name_len;
            uint16_t ex_pos = 0;
            while (ex_pos + 4 <= extra_len) {
                uint16_t hid = read_le16(ex + ex_pos);
                uint16_t hsz = read_le16(ex + ex_pos + 2);
                ex_pos += 4;
                if (ex_pos + hsz > extra_len) break;
                if (hid == 0x0001) {
                    uint16_t zp = 0;
                    if (uncomp_size == 0xFFFFFFFFULL && zp + 8 <= hsz) {
                        uncomp_size = read_le64(ex + ex_pos + zp);
                        zp += 8;
                    }
                    if (comp_size == 0xFFFFFFFFULL && zp + 8 <= hsz) {
                        comp_size = read_le64(ex + ex_pos + zp);
                        zp += 8;
                    }
                    if (local_hdr_offset == 0xFFFFFFFFULL && zp + 8 <= hsz) {
                        local_hdr_offset = read_le64(ex + ex_pos + zp);
                        zp += 8;
                    }
                    break;
                }
                ex_pos += hsz;
            }
        }

        pos += 46 + name_len + extra_len + comment_len;
        entry_idx++;

        if (!zip_is_safe_rel_path(rel_name)) {
            continue;
        }

        if (progress_cb) {
            const char *base = strrchr(rel_name, '/');
            const char *disp = (base && base[1] != '\0') ? base + 1 : rel_name;
            progress_cb(disp, entry_idx, total_u32, user_data);
        }

        char full_out[2048];
        snprintf(full_out, sizeof(full_out), "%s/%s", dest_dir, rel_name);

        size_t flen = strlen(full_out);
        if (flen > 0 && full_out[flen - 1] == '/') {
            full_out[flen - 1] = '\0';
            mkdir_recursive(full_out);
            continue;
        }

        /* Ensure parent directory exists */
        char *last_slash = strrchr(full_out, '/');
        if (last_slash && last_slash > full_out) {
            *last_slash = '\0';
            mkdir_recursive(full_out);
            *last_slash = '/';
        }

        /* Read Local File Header (30 bytes) to find exact compressed data start */
        uint8_t lfh[30];
        if (local_hdr_offset + 30 > file_size ||
            fseeko(fp, (off_t)local_hdr_offset, SEEK_SET) != 0 ||
            fread(lfh, 1, 30, fp) != 30 ||
            read_le32(lfh) != 0x04034b50U) {
            rc = -14;
            break;
        }
        uint16_t lfh_name_len = read_le16(lfh + 26);
        uint16_t lfh_extra_len = read_le16(lfh + 28);
        uint64_t data_offset = local_hdr_offset + 30 + lfh_name_len + lfh_extra_len;
        if (data_offset + comp_size > file_size) {
            rc = -15;
            break;
        }

        if (fseeko(fp, (off_t)data_offset, SEEK_SET) != 0) {
            rc = -16;
            break;
        }

        FILE *out_fp = fopen(full_out, "wb");
        if (!out_fp) {
            g_last_posix_errno = errno;
            rc = -17;
            break;
        }

        if (method == 0) {
            /* STORED */
            uint64_t rem = comp_size;
            while (rem > 0) {
                size_t to_read = rem < IO_CHUNK ? (size_t)rem : IO_CHUNK;
                if (fread(in_buf, 1, to_read, fp) != to_read ||
                    fwrite(in_buf, 1, to_read, out_fp) != to_read) {
                    rc = -18;
                    break;
                }
                rem -= to_read;
            }
        } else if (method == 8) {
            /* DEFLATED (raw deflate stream, windowBits = -MAX_WBITS) */
            z_stream zs;
            memset(&zs, 0, sizeof(zs));
            if (inflateInit2(&zs, -MAX_WBITS) != Z_OK) {
                fclose(out_fp);
                rc = -19;
                break;
            }
            uint64_t rem = comp_size;
            int zret = Z_OK;
            while (rem > 0 && zret != Z_STREAM_END) {
                size_t to_read = rem < IO_CHUNK ? (size_t)rem : IO_CHUNK;
                size_t got = fread(in_buf, 1, to_read, fp);
                if (got == 0) {
                    rc = -20;
                    break;
                }
                rem -= got;
                zs.next_in = in_buf;
                zs.avail_in = (uInt)got;
                do {
                    zs.next_out = out_buf;
                    zs.avail_out = (uInt)IO_CHUNK;
                    zret = inflate(&zs, Z_NO_FLUSH);
                    if (zret != Z_OK && zret != Z_STREAM_END && zret != Z_BUF_ERROR) {
                        rc = -21;
                        break;
                    }
                    size_t have = IO_CHUNK - zs.avail_out;
                    if (have > 0 && fwrite(out_buf, 1, have, out_fp) != have) {
                        rc = -22;
                        break;
                    }
                } while (zs.avail_out == 0 && zret != Z_STREAM_END);
                if (rc != 0) break;
            }
            inflateEnd(&zs);
        } else {
            rc = -23; /* Unsupported compression method */
        }

        fclose(out_fp);
        if (rc != 0) break;
    }

    free(in_buf);
    free(out_buf);
    free(cd_buf);
    fclose(fp);
    return rc;
}

