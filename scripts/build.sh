#!/usr/bin/env bash
# 拼个人站 dist/；编入 llm / vision / research / idea / life / product 内容仓
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DIST="$ROOT/dist"

rm -rf "$DIST"
mkdir -p "$DIST"
cp -a "$ROOT/public/." "$DIST/"

resolve_llm_dir() {
  if [[ -n "${LLM_DIR:-}" && -f "${LLM_DIR}/网站/mkdocs.yml" ]]; then
    echo "$LLM_DIR"
    return
  fi
  # 本机：与 site 并列的 现代大模型
  if [[ -f "$ROOT/../现代大模型/网站/mkdocs.yml" ]]; then
    echo "$ROOT/../现代大模型"
    return
  fi
  # CI / Cloudflare：每次拉公开仓最新 tip，避免 .cache 停在旧 commit
  local cache="$ROOT/.cache/llm"
  mkdir -p "$ROOT/.cache"
  if [[ -d "$cache/.git" ]]; then
    git -C "$cache" fetch --depth 1 origin
    git -C "$cache" reset --hard FETCH_HEAD
  else
    rm -rf "$cache"
    git clone --depth 1 https://github.com/shippingwang/llm.git "$cache"
  fi
  echo "$cache"
}

resolve_research_dir() {
  if [[ -n "${RESEARCH_DIR:-}" && -f "${RESEARCH_DIR}/build.py" ]]; then
    echo "$RESEARCH_DIR"
    return
  fi
  if [[ -f "$ROOT/../research/build.py" ]]; then
    echo "$ROOT/../research"
    return
  fi
  local cache="$ROOT/.cache/research"
  mkdir -p "$ROOT/.cache"
  if [[ -d "$cache/.git" ]]; then
    git -C "$cache" fetch --depth 1 origin
    git -C "$cache" reset --hard FETCH_HEAD
  else
    rm -rf "$cache"
    git clone --depth 1 https://github.com/shippingwang/research.git "$cache"
  fi
  echo "$cache"
}

resolve_idea_dir() {
  if [[ -n "${IDEA_DIR:-}" && -f "${IDEA_DIR}/build.py" ]]; then
    echo "$IDEA_DIR"
    return
  fi
  if [[ -f "$ROOT/../idea/build.py" ]]; then
    echo "$ROOT/../idea"
    return
  fi
  local cache="$ROOT/.cache/idea"
  mkdir -p "$ROOT/.cache"
  if [[ -d "$cache/.git" ]]; then
    git -C "$cache" fetch --depth 1 origin
    git -C "$cache" reset --hard FETCH_HEAD
  else
    rm -rf "$cache"
    git clone --depth 1 https://github.com/shippingwang/idea.git "$cache"
  fi
  echo "$cache"
}

resolve_vision_dir() {
  if [[ -n "${VISION_DIR:-}" && -f "${VISION_DIR}/网站/mkdocs.yml" ]]; then
    echo "$VISION_DIR"
    return
  fi
  if [[ -f "$ROOT/../现代视觉模型/网站/mkdocs.yml" ]]; then
    echo "$ROOT/../现代视觉模型"
    return
  fi
  local cache="$ROOT/.cache/vlm"
  mkdir -p "$ROOT/.cache"
  if [[ -d "$cache/.git" ]]; then
    git -C "$cache" fetch --depth 1 origin
    git -C "$cache" reset --hard FETCH_HEAD
  else
    rm -rf "$cache"
    git clone --depth 1 https://github.com/shippingwang/vlm.git "$cache"
  fi
  echo "$cache"
}

resolve_life_dir() {
  if [[ -n "${LIFE_DIR:-}" && -f "${LIFE_DIR}/build.py" ]]; then
    echo "$LIFE_DIR"
    return
  fi
  if [[ -f "$ROOT/../life/build.py" ]]; then
    echo "$ROOT/../life"
    return
  fi
  local cache="$ROOT/.cache/life"
  mkdir -p "$ROOT/.cache"
  if [[ -d "$cache/.git" ]]; then
    git -C "$cache" fetch --depth 1 origin
    git -C "$cache" reset --hard FETCH_HEAD
  else
    rm -rf "$cache"
    git clone --depth 1 https://github.com/shippingwang/life.git "$cache"
  fi
  echo "$cache"
}

resolve_product_dir() {
  if [[ -n "${PRODUCT_DIR:-}" && -f "${PRODUCT_DIR}/build.py" ]]; then
    echo "$PRODUCT_DIR"
    return
  fi
  if [[ -f "$ROOT/../product/build.py" ]]; then
    echo "$ROOT/../product"
    return
  fi
  local cache="$ROOT/.cache/product"
  mkdir -p "$ROOT/.cache"
  if [[ -d "$cache/.git" ]]; then
    git -C "$cache" fetch --depth 1 origin
    git -C "$cache" reset --hard FETCH_HEAD
  else
    rm -rf "$cache"
    git clone --depth 1 https://github.com/shippingwang/product.git "$cache"
  fi
  echo "$cache"
}

write_placeholder() {
  mkdir -p "$DIST/book/llm"
  cat >"$DIST/book/llm/index.html" <<'HTML'
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>现代大模型</title>
  <meta http-equiv="refresh" content="0;url=/book/" />
  <link rel="canonical" href="https://shippingwang.com/book/" />
  <script>location.replace("/book/");</script>
</head>
<body>
  <p><a href="/book/">书架</a></p>
</body>
</html>
HTML
}

build_book() {
  local llm web
  llm="$(resolve_llm_dir)"
  web="$llm/网站"
  echo "book source → $web"

  if ! command -v python3 >/dev/null; then
    echo "no python3, skip book" >&2
    write_placeholder
    return
  fi

  python3 -m pip install -q -r "$web/requirements.txt"
  # sync 失败也不挡：用仓里已有 docs 继续 build
  if [[ -f "$web/sync_content.py" ]]; then
    python3 "$web/sync_content.py" || echo "sync_content failed, using existing docs" >&2
  fi
  python3 -m mkdocs build --config-file "$web/mkdocs.yml"

  rm -rf "$DIST/book/llm"
  mkdir -p "$DIST/book/llm"
  cp -a "$web/site/." "$DIST/book/llm/"
  # 丛书入口在 /book/ 书架；/book/llm/ 不再单独列三册
  cat >"$DIST/book/llm/index.html" <<'HTML'
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>现代大模型</title>
  <meta http-equiv="refresh" content="0;url=/book/" />
  <link rel="canonical" href="https://shippingwang.com/book/" />
  <script>location.replace("/book/");</script>
</head>
<body>
  <p><a href="/book/">书架</a></p>
</body>
</html>
HTML
  echo "book → $DIST/book/llm"
}

if build_book; then
  :
else
  echo "book build failed, placeholder" >&2
  write_placeholder
fi

write_vision_placeholder() {
  mkdir -p "$DIST/book/vision"
  cat >"$DIST/book/vision/index.html" <<'HTML'
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>现代视觉模型</title>
  <meta http-equiv="refresh" content="0;url=/book/" />
  <link rel="canonical" href="https://shippingwang.com/book/" />
  <script>location.replace("/book/");</script>
</head>
<body>
  <p><a href="/book/">书架</a></p>
</body>
</html>
HTML
}

build_vision() {
  local vlm web
  vlm="$(resolve_vision_dir)"
  web="$vlm/网站"
  echo "vision source → $web"
  if [[ -d "$vlm/.git" ]]; then echo "vision git → $(git -C "$vlm" rev-parse --short HEAD)"; fi

  if ! command -v python3 >/dev/null; then
    echo "no python3, skip vision" >&2
    write_vision_placeholder
    return
  fi
  if [[ ! -f "$web/mkdocs.yml" ]]; then
    echo "vision mkdocs missing" >&2
    write_vision_placeholder
    return 1
  fi

  python3 -m pip install -q -r "$web/requirements.txt"
  if [[ -f "$web/sync_content.py" ]]; then
    python3 "$web/sync_content.py" || echo "vision sync_content failed, using existing docs" >&2
  fi
  python3 -m mkdocs build --config-file "$web/mkdocs.yml"

  rm -rf "$DIST/book/vision"
  mkdir -p "$DIST/book/vision"
  cp -a "$web/site/." "$DIST/book/vision/"
  cat >"$DIST/book/vision/index.html" <<'HTML'
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>现代视觉模型</title>
  <meta http-equiv="refresh" content="0;url=/book/" />
  <link rel="canonical" href="https://shippingwang.com/book/" />
  <script>location.replace("/book/");</script>
</head>
<body>
  <p><a href="/book/">书架</a></p>
</body>
</html>
HTML
  echo "vision → $DIST/book/vision"
}

if build_vision; then
  :
else
  echo "vision build failed, placeholder" >&2
  write_vision_placeholder
fi

build_research() {
  local src
  src="$(resolve_research_dir)"
  echo "research source → $src"
  if ! command -v python3 >/dev/null; then
    echo "no python3, skip research" >&2
    return 1
  fi
  python3 "$src/build.py"
  rm -rf "$DIST/research"
  mkdir -p "$DIST/research"
  cp -a "$src/dist/." "$DIST/research/"
  echo "research → $DIST/research"
}

if build_research; then
  :
else
  echo "research build failed; keeping public/research placeholder" >&2
fi

build_idea() {
  local src
  src="$(resolve_idea_dir)"
  echo "idea source → $src"
  if ! command -v python3 >/dev/null; then
    echo "no python3, skip idea" >&2
    return 1
  fi
  if [[ ! -f "$src/build.py" ]]; then
    echo "idea build.py missing" >&2
    return 1
  fi
  python3 "$src/build.py"
  rm -rf "$DIST/idea"
  mkdir -p "$DIST/idea"
  cp -a "$src/dist/." "$DIST/idea/"
  echo "idea → $DIST/idea"
}

if build_idea; then
  :
else
  echo "idea build failed; keeping public/idea placeholder" >&2
fi

build_life() {
  local src
  src="$(resolve_life_dir)"
  echo "life source → $src"
  if ! command -v python3 >/dev/null; then
    echo "no python3, skip life" >&2
    return 1
  fi
  if [[ ! -f "$src/build.py" ]]; then
    echo "life build.py missing" >&2
    return 1
  fi
  python3 "$src/build.py"
  rm -rf "$DIST/life"
  mkdir -p "$DIST/life"
  cp -a "$src/dist/." "$DIST/life/"
  echo "life → $DIST/life"
}

if build_life; then
  :
else
  echo "life build failed; keeping public/life placeholder" >&2
fi

build_product() {
  local src
  src="$(resolve_product_dir)"
  echo "product source → $src"
  if ! command -v python3 >/dev/null; then
    echo "no python3, skip product" >&2
    return 1
  fi
  if [[ ! -f "$src/build.py" ]]; then
    echo "product build.py missing" >&2
    return 1
  fi
  python3 "$src/build.py"
  rm -rf "$DIST/product"
  mkdir -p "$DIST/product"
  cp -a "$src/dist/." "$DIST/product/"
  echo "product → $DIST/product"
}

if build_product; then
  :
else
  echo "product build failed; keeping public/product placeholder" >&2
fi

echo "built → $DIST"
