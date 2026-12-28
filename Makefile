# 默认构建会在日志中列出所用字体模式。交稿请用 make release。
HEITI := $(firstword $(wildcard /System/Library/AssetsV2/com_apple_MobileAsset_Font*/*/AssetData/STHEITI.ttf))
ifneq ($(HEITI),)
export OSFONTDIR := $(dir $(HEITI))$(if $(OSFONTDIR),:$(OSFONTDIR))
endif

# 避免系统 TeX 缓存只读；缓存不随源文件提交。
export TEXMFVAR ?= $(CURDIR)/.tex-cache
export TEXMFCACHE ?= $(TEXMFVAR)
ifndef PYTHON
PYTHON := $(shell for p in python3 /opt/homebrew/bin/python3; do \
  if "$$p" -c 'import fontTools' 2>/dev/null; then echo "$$p"; break; fi; done)
endif
FONTS := .fonts/FandolSong-Regular.ttf .fonts/FandolSong-Bold.ttf
SOURCES := thesis.tex thesis.sty $(wildcard chapters/*/*.tex) ref.bib figures/char.png figures/logo.png
COMPILE := latexmk -lualatex -silent -halt-on-error -file-line-error -interaction=nonstopmode

# 两种模式使用同一份 LuaTeX 缓存，避免同一次 make 并发写入。
.NOTPARALLEL:
.PHONY: all thesis.pdf release portable preview example clean distclean song-fonts
all: thesis.pdf

song-fonts: $(FONTS)
.fonts/FandolSong-%.ttf: convert_song.py
	@test -n "$(PYTHON)" || { echo '需要 Python 3 和 fonttools，或使用 make portable。'; exit 1; }
	mkdir -p .fonts
	"$(PYTHON)" convert_song.py $@

# 交稿模式先检查字体和日志，检查不通过时保留现有 PDF 与编译日志。
release: STRICT = yes
release: thesis.pdf
ifneq ($(strip $(PYTHON)),)
thesis.pdf example: song-fonts
endif
thesis.pdf: $(SOURCES)
	mkdir -p "$(TEXMFVAR)"
	$(COMPILE) -outdir=.thesis-build thesis.tex
	@grep '^REPORT-FONTS:' .thesis-build/thesis.log
	@if [ "$(STRICT)" = yes ]; then \
	  grep -q '^REPORT-FONTS: native' .thesis-build/thesis.log || \
	    { echo '正式字体不齐，请检查 .fonts、STHEITI.ttf 和 Times New Roman。'; exit 1; }; \
	  test -s .thesis-build/thesis.blg || { echo '未生成 BibTeX 日志。'; exit 1; }; \
	  if grep -E 'Warning:|Missing character:|Overfull .' .thesis-build/thesis.log || \
	     grep -E 'Warning--|error message' .thesis-build/thesis.blg; then \
	    echo '请检查 .thesis-build 中的排版或引用问题。'; exit 1; \
	  fi; \
	fi
	mv -f .thesis-build/thesis.pdf thesis.pdf
	rm -rf .thesis-build

# 协作模式固定使用 TeX Live 字体，单独输出，不覆盖正式版。
portable: $(SOURCES)
	mkdir -p "$(TEXMFVAR)"
	$(COMPILE) -outdir=.portable-build -usepretex='\def\ReportPortable{1}' thesis.tex
	@grep '^REPORT-FONTS: portable' .portable-build/thesis.log
	mv -f .portable-build/thesis.pdf thesis-portable.pdf
	rm -rf .portable-build

# 独立样例只演示正文、时序图、三线表与用例规约。
example: examples/layout.tex thesis.sty
	mkdir -p "$(TEXMFVAR)"
	$(COMPILE) -outdir=.example-build examples/layout.tex
	mv -f .example-build/layout.pdf layout-example.pdf
	rm -rf .example-build

preview: thesis.pdf
	gs -q -dSAFER -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dNoOutputFonts \
		-sOutputFile=.thesis-preview.tmp.pdf thesis.pdf
	mv -f .thesis-preview.tmp.pdf thesis-preview.pdf

clean:
	rm -rf .thesis-build .portable-build .example-build
	rm -f .thesis-preview.tmp.pdf
	rm -f $(addprefix thesis.,aux bbl blg fdb_latexmk fls log out toc lof lot xdv synctex.gz)

distclean: clean
	rm -f thesis.pdf thesis-preview.pdf thesis-portable.pdf layout-example.pdf
