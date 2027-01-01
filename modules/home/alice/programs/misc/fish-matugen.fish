set -g fish_color_normal normal
set -g fish_color_command {{colors.primary.default.hex_stripped}} --bold
set -g fish_color_keyword {{colors.primary.default.hex_stripped}} --bold
set -g fish_color_builtin {{colors.primary.default.hex_stripped}} --bold
set -g fish_color_function {{colors.primary.default.hex_stripped}} --bold
set -g fish_color_param <* if {{is_dark_mode}} *>{{colors.secondary_fixed_dim.default.hex_stripped}}<* else *>{{colors.secondary.default.hex_stripped}}<* endif *>
set -g fish_color_option <* if {{is_dark_mode}} *>{{colors.primary_fixed_dim.default.hex_stripped}}<* else *>{{colors.primary.default.hex_stripped}}<* endif *> --bold
set -g fish_color_quote {{colors.tertiary.default.hex_stripped}}
set -g fish_color_escape <* if {{is_dark_mode}} *>{{colors.tertiary_fixed_dim.default.hex_stripped}}<* else *>{{colors.tertiary.default.hex_stripped}}<* endif *>
set -g fish_color_comment {{colors.outline.default.hex_stripped}}
set -g fish_color_operator {{colors.on_surface_variant.default.hex_stripped}}
set -g fish_color_redirection {{colors.secondary.default.hex_stripped}}
set -g fish_color_end {{colors.primary.default.hex_stripped}} --bold
set -g fish_color_error {{colors.on_error.default.hex_stripped}} --background={{colors.error.default.hex_stripped}} --bold
set -g fish_color_match {{colors.primary.default.hex_stripped}} --underline
set -g fish_color_valid_path <* if {{is_dark_mode}} *>{{colors.primary_fixed_dim.default.hex_stripped}}<* else *>{{colors.primary.default.hex_stripped}}<* endif *> --underline
set -g fish_color_autosuggestion {{colors.outline.default.hex_stripped}}
set -g fish_color_selection {{colors.on_primary_container.default.hex_stripped}} --background={{colors.primary_container.default.hex_stripped}} --bold
set -g fish_color_search_match {{colors.on_surface.default.hex_stripped}} --background={{colors.surface_container_highest.default.hex_stripped}} --bold
set -g fish_color_history_current {{colors.on_surface.default.hex_stripped}} --bold
set -g fish_color_cancel {{colors.outline.default.hex_stripped}}
set -g fish_color_cwd <* if {{is_dark_mode}} *>{{colors.primary_fixed_dim.default.hex_stripped}}<* else *>{{colors.primary.default.hex_stripped}}<* endif *>
set -g fish_color_cwd_root {{colors.error.default.hex_stripped}}
set -g fish_color_user {{colors.secondary.default.hex_stripped}}
set -g fish_color_host {{colors.tertiary.default.hex_stripped}}
set -g fish_color_host_remote <* if {{is_dark_mode}} *>{{colors.tertiary_fixed_dim.default.hex_stripped}}<* else *>{{colors.tertiary.default.hex_stripped}}<* endif *>
set -g fish_color_status {{colors.error.default.hex_stripped}}
set -g fish_pager_color_progress {{colors.on_surface_variant.default.hex_stripped}} --background={{colors.surface_container_high.default.hex_stripped}}
set -g fish_pager_color_prefix {{colors.primary.default.hex_stripped}} --bold --underline
set -g fish_pager_color_completion {{colors.on_surface.default.hex_stripped}}
set -g fish_pager_color_description {{colors.outline.default.hex_stripped}}
set -g fish_pager_color_selected_background --background={{colors.primary_container.default.hex_stripped}}
set -g fish_pager_color_selected_prefix {{colors.on_primary_container.default.hex_stripped}} --bold --underline
set -g fish_pager_color_selected_completion {{colors.on_primary_container.default.hex_stripped}}
set -g fish_pager_color_selected_description {{colors.on_primary_container.default.hex_stripped}}
