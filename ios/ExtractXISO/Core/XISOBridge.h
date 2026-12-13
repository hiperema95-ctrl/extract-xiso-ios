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

/* Scan an Xbox 360 formatted USB drive / Content directory for GOD & Installed Disc packages */
int xiso_scan_usb_god_games(
    const char *root_path,
    xiso_god_entry_t *out_games,
    uint32_t max_games,
    uint32_t *out_count
);

/* Convert an Xbox 360 GOD / Installed Disc (.data/Data0000...) container directly to trimmed XISO */
int xiso_convert_god_to_iso(
    const char *data_dir_path,
    const char *dest_iso_path,
    xiso_progress_cb progress_cb,
    void *user_data
);

/* Create a new XISO image from any loose game folder on USB or iPhone (-c mode) */
int xiso_create_from_folder(
    const char *src_dir,
    const char *dest_iso_path,
    bool patch_xbe,
    xiso_progress_cb progress_cb,
    void *user_data
);

#ifdef __cplusplus
}
#endif

#endif /* XISOBridge_h */
