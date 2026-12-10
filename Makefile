# tuitube — install the script and the bundled mpv config.
#
# Override locations on the command line, e.g.:
#   make install PREFIX=/usr/local
#   make install CONFIG_DIR=/etc/xdg

PREFIX             ?= $(HOME)/.local
BINDIR             ?= $(PREFIX)/bin
CONFIG_DIR         ?= $(if $(XDG_CONFIG_HOME),$(XDG_CONFIG_HOME),$(HOME)/.config)
MPV_DIR            ?= $(CONFIG_DIR)/mpv
TUITUBE_CONFIG_DIR ?= $(CONFIG_DIR)/tuitube
TARGET             ?= $(BINDIR)/tuitube

.DEFAULT_GOAL := help

.PHONY: help install install-script install-mpv install-config uninstall uninstall-mpv check

help:
	@printf '%s\n' \
		'tuitube installation' \
		'' \
		'  make install        Install tuitube, mpv config, and config example' \
		'  make install-script Install only the tuitube executable' \
		'  make install-mpv    Copy only the mpv config' \
		'  make install-config Install config.example to the tuitube config dir' \
		'  make uninstall      Remove the tuitube executable (config is kept)' \
		'  make uninstall-mpv  Remove the files copied from mpv/' \
		'  make check          Check that runtime dependencies are present' \
		'' \
		'Variables (current values):' \
		'  PREFIX             $(PREFIX)' \
		'  BINDIR             $(BINDIR)' \
		'  CONFIG_DIR         $(CONFIG_DIR)' \
		'  TUITUBE_CONFIG_DIR $(TUITUBE_CONFIG_DIR)' \
		'  MPV_DIR            $(MPV_DIR)'

install: install-script install-mpv install-config
	@printf '\nInstalled %s\n' '$(TARGET)'
	@printf 'Copied mpv config to %s\n' '$(MPV_DIR)'
	@printf 'Installed config to %s\n' '$(TUITUBE_CONFIG_DIR)'
	@case ":$$PATH:" in \
		*":$(BINDIR):"*) ;; \
		*) printf '\nNote: %s is not in your PATH.\n' '$(BINDIR)' ;; \
	esac

install-script: $(TARGET)

$(TARGET): tuitube
	install -d '$(BINDIR)'
	install -m 755 tuitube '$(TARGET)'

install-mpv:
	install -d '$(MPV_DIR)'
	cp -a mpv/. '$(MPV_DIR)/'
	@printf 'Copied mpv config to %s\n' '$(MPV_DIR)'

install-config:
	install -d '$(TUITUBE_CONFIG_DIR)'
	install -m 644 config.example '$(TUITUBE_CONFIG_DIR)/config.example'
	@if [ ! -e '$(TUITUBE_CONFIG_DIR)/config' ]; then \
		install -m 644 config.example '$(TUITUBE_CONFIG_DIR)/config'; \
		printf 'Created %s\n' '$(TUITUBE_CONFIG_DIR)/config'; \
	else \
		printf 'Config exists, keeping %s\n' '$(TUITUBE_CONFIG_DIR)/config'; \
	fi

uninstall:
	rm -f '$(TARGET)'
	@printf 'Removed %s\n' '$(TARGET)'

# Removes only the files that exist in ./mpv, so anything else you keep
# in $(MPV_DIR) is left untouched.
uninstall-mpv:
	@if [ -d '$(MPV_DIR)' ]; then \
		cd mpv && find . -type f -printf '%P\n' | while IFS= read -r f; do \
			rm -f '$(MPV_DIR)/'"$$f"; \
		done; \
		find '$(MPV_DIR)' -mindepth 1 -type d -empty -delete; \
		printf 'Removed mpv config files from %s\n' '$(MPV_DIR)'; \
	else \
		printf 'Nothing to remove: %s does not exist\n' '$(MPV_DIR)'; \
	fi

check:
	@missing=0; \
	for cmd in mpv fzf yt-dlp ffmpeg; do \
		if command -v "$$cmd" >/dev/null 2>&1; then \
			printf '  ok       %s\n' "$$cmd"; \
		else \
			printf '  MISSING  %s\n' "$$cmd"; \
			missing=1; \
		fi; \
	done; \
	exit $$missing
