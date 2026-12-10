#!/bin/bash
# Lays out a build folder for one ACCA course from teaching/acca/$COURSE/source,
# matching the paths the course's render scripts expect.
# Usage: COURSE=financial-management SITE_REPO=<clone of andrewprimmer.github.io> bash scripts/acca-setup.sh [--no-tts]
set -e
REPO=${SITE_REPO:-$GITHUB_WORKSPACE/site}
case "$COURSE" in
  performance-management) code=pm; builder=pmbuild.py ;;
  taxation) code=tx; builder=txbuild.py ;;
  audit-and-assurance) code=aa; builder=aabuild.py ;;
  corporate-and-business-law) code=lw; builder=lwbuild.py ;;
  financial-management) code=fm; builder=fmbuild.py ;;
  financial-reporting) code=fr; builder=frbuild.py ;;
  *) echo "Unknown course: $COURSE"; exit 1 ;;
esac
ROOT=/home/claude/$code; SRC=$REPO/teaching/acca/$COURSE/source
TTS_DIR=${TTS_DIR:-/home/claude/tts}; FONT_DIR=${FONT_DIR:-/usr/share/fonts/truetype/google-fonts/ofl/firasans}
[ -w /home/claude ] 2>/dev/null || { sudo mkdir -p /home/claude; sudo chown "$(id -u):$(id -g)" /home/claude; }
mkdir -p $ROOT/src $ROOT/out/videos $ROOT/out/posters $ROOT/lecture_out $ROOT/scripts
find $SRC -maxdepth 1 -type f -exec cp {} $ROOT/src/ \;
find $SRC -maxdepth 1 -type f -exec cp {} $ROOT/ \;
cp -r $SRC/lectures $SRC/narration $ROOT/
# fonts
if [ ! -f $FONT_DIR/FiraSans-Bold.ttf ]; then
  sudo mkdir -p $FONT_DIR; sudo chown "$(id -u):$(id -g)" $FONT_DIR
  for w in Thin ExtraLight Light Regular Medium SemiBold Bold ExtraBold Black Italic MediumItalic SemiBoldItalic BoldItalic; do
    curl -sfL -o $FONT_DIR/FiraSans-$w.ttf https://raw.githubusercontent.com/google/fonts/main/ofl/firasans/FiraSans-$w.ttf || echo "font $w not downloaded"
  done
fi
# voice model
if [ "$1" != "--no-tts" ]; then
  mkdir -p $TTS_DIR
  for f in kokoro-v1.0.onnx voices-v1.0.bin; do
    [ -s $TTS_DIR/$f ] || curl -sfL -o $TTS_DIR/$f https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0/$f
  done
fi
(cd $ROOT && python3 src/split.py > /dev/null)
if [ -n "$GITHUB_ENV" ]; then
  { echo "ROOT=$ROOT"; echo "BUILDER=$builder"; for v in AA_ROOT LW_ROOT FM_ROOT ACCA_ROOT; do echo "$v=$ROOT"; done; } >> "$GITHUB_ENV"
fi
echo "Build folder ready: $ROOT ($builder)"
