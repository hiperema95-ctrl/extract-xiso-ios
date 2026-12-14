#ifndef XISOBridge_h
#define XISOBridge_h

#include <stdint.h>
#include <stddef.h>
#include <stdbool.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct {
    char path[512];
    char name[256];
    uint32_t start_sector;
    uint32_t size_bytes;
    uint8_t attributes;
    bool is_directory;
} xiso_node_t;

typedef struct {
    uint64_t partition_offset;
    uint32_t root_dir_sector;
    uint32_t root_dir_size;
    uint32_t total_files;
    uint32_t total_dirs;
    uint64_t total_bytes;
    char title_name[64];
    char title_id[16];
} xiso_volume_info_t;

typedef struct {
    char header_path[1024];
    char data_dir_path[1024];
    char title_name[128];
    char title_id[16];
    uint32_t content_type;
    uint32_t chunk_count;
    uint64_t total_size_bytes;
    bool enhanced_gdf;
} xiso_god_entry_t;

typedef void (*xiso_progress_cb)(const char *current_file, uint32_t processed_files, uint32_t total_files, void *user_data);

int xiso_inspect_image(
    const char *iso_path,
    xiso_volume_info_t *out_info,
    xiso_node_t *out_nodes,
    uint32_t max_nodes,
    uint32_t *out_node_count
);

int xiso_extract_all(
    const char *iso_path,
    const char *dest_dir,
    bool patch_xbe,
    xiso_progress_cb progress_cb,
    void *user_data
);

int xiso_extract_single_file(
    const char *iso_path,
    uint64_t partition_offset,
    uint32_t start_sector,
    uint32_t size_bytes,
    const char *dest_file_path,
    bool patch_xbe
);

int xiso_rewrite_optimized(
    const char *source_iso_path,
    const char *dest_iso_path,
    bool patch_xbe,
    xiso_progress_cb progress_cb,
    void *user_data
);

typedef struct {
    char name[256];
    char full_path[1024];
    char display_title[128]; /* Decoded STFS title or Xbox 360 category label */
    char title_id[16];       /* 8-char hex Title ID if STFS or TitleID folder */
    char category_label[64]; /* e.g. "Games on Demand", "DLC", "Title Update", "Hidden System" */
    uint32_t content_type;   /* STFS content type (0x7000, 0x4000, 0x0002 DLC, etc.) */
    uint64_t size_bytes;
    bool is_directory;
    bool is_hidden;          /* FAT32 UF_HIDDEN or dotfile */
    bool is_god_data_dir;    /* True if directory contains Data0000 (SVOD -> XISO ready) */
    bool has_sibling_god_data; /* True if STFS header file has sibling <name>.data/Data0000 */
    char god_data_path[1024]; /* Direct path to .data folder if convertible to XISO */
    uint32_t god_chunk_count;
} xiso_usb_item_t;

/* Read Xbox 360 USB drive label from name.txt (UTF-16BE/LE or UTF-8) if present */
int xiso_read_usb_label(
    const char *usb_root_path,
    char *out_label,
    size_t out_label_size
);

/* Fast single-level POSIX directory listing that REVEALS FAT32 hidden Xbox 360 folders (Content, Xbox360) */
int xiso_list_usb_directory(
    const char *dir_path,
    xiso_usb_item_t *out_items,
    uint32_t max_items,
    uint32_t *out_count
);

/* Returns last POSIX errno recorded by xiso_list_usb_directory or file I/O calls */
int xiso_get_last_errno(void);

/* POSIX stat() probe helper for Swift diagnostics (avoids Swift Darwin.stat struct/func ambiguity) */
int xiso_probe_path(const char *path, bool *out_is_dir, int *out_errno);

/* Stream-copy a single file or entire folder (e.g. DLC / Title Update / Save) from USB directly to iPhone */
int xiso_copy_usb_item_to_local(
    const char *src_path,
    const char *dest_path,
    xiso_progress_cb progress_cb,
    void *user_data
);

/* Scan an Xbox 360 formatted USB drive / Content directory for GOD & Installed Disc packages */
int xiso_scan_usb_god_games(
    const char *root_path,
    xiso_god_entry_t *out_games,
    uint32_t max_games,
    uint32_t *out_count
);

typedef void (*xiso_god_progress_cb)(
    const char *current_chunk,
    uint32_t current_chunk_index,
    uint32_t total_chunks,
    uint64_t bytes_processed,
    uint64_t total_bytes,
    void *user_data
);

typedef struct {
    bool has_svod_header;
    bool enhanced_gdf_layout;
    uint32_t svod_data_block_count;
    uint32_t svod_start_data_block;
    uint64_t vd_stream_offset;
    uint32_t orig_root_dir_sector;
    uint32_t final_root_dir_sector;
    uint32_t root_dir_size;
    int64_t gdf_to_stream_delta;
    int64_t sector_delta_applied;
    uint32_t rebased_dirs;
    uint32_t rebased_entries;
    bool validated_ok;
    bool found_default_xex;
    uint32_t validated_total_files;
    uint64_t output_size_bytes;
    char diag_summary[512];
} xiso_god_result_t;

/* Cooperative cancellation for long-running streaming conversions */
void xiso_cancel_active_task(void);
void xiso_reset_cancel_flag(void);

/* Convert an Xbox 360 GOD / Installed Disc (.data/Data0000...) container directly to trimmed XISO */
int xiso_convert_god_to_iso(
    const char *data_dir_path,
    const char *dest_iso_path,
    xiso_progress_cb progress_cb,
    void *user_data
);

/* Extended God2Iso-grade streaming converter with byte progress, sector rebasing, validation, and diagnostics */
int xiso_convert_god_to_iso_ex(
    const char *data_dir_path,
    const char *dest_iso_path,
    xiso_god_progress_cb progress_cb,
    void *user_data,
    xiso_god_result_t *out_result
);

/* Create a new XISO image from any loose game folder on USB or iPhone (-c mode) */
int xiso_create_from_folder(
    const char *src_dir,
    const char *dest_iso_path,
    bool patch_xbe,
    xiso_progress_cb progress_cb,
    void *user_data
);

/* Streaming ZIP & ZIP64 archive extractor (handles >4GB Xbox 360 folders & Apple Files.app ZIPs) */
int xiso_extract_zip(
    const char *zip_path,
    const char *dest_dir,
    xiso_progress_cb progress_cb,
    void *user_data
);

#ifdef __cplusplus
}
#endif

#endif /* XISOBridge_h */
