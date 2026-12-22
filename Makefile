# make 生成 thesis.pdf，编译失败时保留 .thesis-build/thesis.log 供排查。
# macOS 下载的华文黑体可能位于系统字体资源目录。
HEITI := $(firstword $(wildcard /System/Library/AssetsV2/com_apple_MobileAsset_Font*/*/AssetData/STHEITI.ttf))
ifneq ($(HEITI),)
export OSFONTDIR := $(dir $(HEITI))$(if $(OSFONTDIR),:$(OSFONTDIR))
endif

.PHONY: all thesis.pdf preview clean distclean

all: thesis.pdf

thesis.pdf: thesis.tex thesis.sty ref.bib figures/char.png figures/logo.png
	latexmk -xelatex -silent -halt-on-error -file-line-error -interaction=nonstopmode \
		-outdir=.thesis-build thesis.tex
	mv -f .thesis-build/thesis.pdf thesis.pdf
	$(MAKE) clean

# make preview 另生成文字转为矢量轮廓的兼容预览版，仅此目标需要 Ghostscript。
preview: thesis.pdf
	gs -q -dSAFER -dBATCH -dNOPAUSE -sDEVICE=pdfwrite -dNoOutputFonts \
		-sOutputFile=.thesis-preview.tmp.pdf thesis.pdf
	mv -f .thesis-preview.tmp.pdf thesis-preview.pdf

# 同时兼容编辑器直接在当前目录编译生成的辅助文件。
clean:
	rm -rf .thesis-build
	rm -f .thesis-preview.tmp.pdf
	rm -f $(addprefix thesis.,aux bbl blg fdb_latexmk fls log out toc lof lot xdv synctex.gz)

distclean: clean
	rm -f thesis.pdf thesis-preview.pdf
