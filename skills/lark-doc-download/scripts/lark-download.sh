#!/bin/bash
# lark-download.sh — 飞书文档下载器（含图片/视频）
# 用法:
#   lark-download.sh <output_dir> <url_or_token> [url_or_token...]
#   lark-download.sh <output_dir> --wiki-space <space_id> [--parent <node_token>]
#
# 依赖: lark-cli (已登录 user 身份), perl, jq

set -uo pipefail

# ── 配置 ──────────────────────────────────────────
DELAY_FETCH=3      # 文档 fetch 间隔（秒）
DELAY_MEDIA=1      # 媒体下载间隔（秒）
DELAY_RETRY=30     # 限流重试等待（秒）
MAX_RETRY=3        # 单次下载最大重试
IDENTITY="user"    # lark-cli 身份

# ── 颜色输出 ──────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[0;33m'; CYAN='\033[0;36m'; NC='\033[0m'
info()  { echo -e "${CYAN}[INFO]${NC} $*"; }
ok()    { echo -e "${GREEN}[OK]${NC} $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
fail()  { echo -e "${RED}[FAIL]${NC} $*"; }

# ── 统计（用文件避免 subshell 丢失） ─────────────
STAT_FILE=$(mktemp)
echo "0 0 0 0" > "$STAT_FILE"  # docs imgs files fail
stat_inc() {
  local field="$1"
  local vals
  read -r d i f e < "$STAT_FILE"
  case "$field" in
    docs)  d=$((d + 1)) ;;
    imgs)  i=$((i + 1)) ;;
    files) f=$((f + 1)) ;;
    fail)  e=$((e + 1)) ;;
  esac
  echo "$d $i $f $e" > "$STAT_FILE"
}
stat_get() { cat "$STAT_FILE"; }

# ── URL → token 提取 ──────────────────────────────
extract_token() {
  local input="$1"
  # 已经是纯 token（无 / 和 ?）
  if [[ "$input" != *"/"* && "$input" != *"?"* ]]; then
    echo "$input"
    return
  fi
  # URL 格式: feishu.cn/wiki/TOKEN 或 feishu.cn/docx/TOKEN
  echo "$input" | perl -ne '
    if (m{/(wiki|docx|doc|sheets|base|slides|minutes)/([A-Za-z0-9_-]+)}) {
      print "$2\n";
    } elsif (m{token=([A-Za-z0-9_-]+)}) {
      print "$1\n";
    } else {
      # 最后一段路径
      s/\?.*//; s|.*/||; print;
    }
  '
}

# 判断 URL 类型
detect_type() {
  local input="$1"
  if [[ "$input" == *"/wiki/"* ]]; then
    echo "wiki"
  elif [[ "$input" == *"/docx/"* ]]; then
    echo "docx"
  else
    echo "auto"
  fi
}

# ── Wiki 节点解析 ─────────────────────────────────
resolve_wiki_node() {
  local token="$1"
  lark-cli wiki spaces get_node --params "{\"token\": \"$token\"}" --as "$IDENTITY" 2>/dev/null
}

# ── Wiki 空间子节点列表 ───────────────────────────
list_wiki_children() {
  local space_id="$1"
  local parent_token="${2:-}"
  local params="{\"page_size\": 50"
  if [ -n "$parent_token" ]; then
    params="$params, \"parent_node_token\": \"$parent_token\""
  fi
  params="$params}"
  lark-cli api GET "/open-apis/wiki/v2/spaces/$space_id/nodes" --params "$params" --as "$IDENTITY" 2>/dev/null
}

# ── 递归遍历 wiki 空间 ───────────────────────────
# 输出格式: obj_token|rel_path|title|has_child|node_token|space_id
walk_wiki_tree() {
  local space_id="$1"
  local parent_token="${2:-}"
  local rel_path="${3:-.}"

  local response
  response=$(list_wiki_children "$space_id" "$parent_token")
  local code
  code=$(echo "$response" | perl -ne 'print $1 if /"code"\s*:\s*(\d+)/')
  if [ "$code" != "0" ]; then
    warn "Failed to list children for $parent_token"
    return
  fi

  # 解析 items
  echo "$response" | perl -MJSON::PP -e '
    my $json = do { local $/; <STDIN> };
    my $data = decode_json($json);
    my $items = $data->{data}{items} // [];
    my $rel = "'"$rel_path"'";
    for my $item (@$items) {
      my $title = $item->{title};
      my $safe_title = $title;
      $safe_title =~ s/[\/\\:*?"<>|]/-/g;  # 文件名安全
      printf "%s|%s|%s|%s|%s|%s\n",
        $item->{obj_token},
        ($item->{has_child} ? "$rel/$safe_title" : $rel),
        $safe_title,
        ($item->{has_child} ? "true" : "false"),
        $item->{node_token},
        $item->{space_id} // "'"$space_id"'";
    }
  ' | while IFS='|' read -r obj_token item_path title has_child node_token sid; do
    echo "$obj_token|$item_path|$title|$has_child|$node_token|$sid"

    # 递归子节点
    if [ "$has_child" = "true" ]; then
      sleep "$DELAY_FETCH"
      walk_wiki_tree "$sid" "$node_token" "$item_path"
    fi
  done
}

# ── 下载单个文档（含媒体） ───────────────────────
# download_doc <obj_token> <output_dir> <filename>
download_doc() {
  local obj_token="$1"
  local out_dir="$2"
  local filename="$3"
  local md_file="$out_dir/$filename.md"

  # 跳过已存在
  if [ -f "$md_file" ]; then
    info "Skip (exists): $filename"
    return 0
  fi

  mkdir -p "$out_dir"

  # Step 1: Fetch document
  info "Fetching: $filename"
  local content
  local retry=0
  while [ $retry -lt $MAX_RETRY ]; do
    content=$(lark-cli docs +fetch --doc "$obj_token" --as "$IDENTITY" --format pretty 2>&1)
    local exit_code=$?
    if [ $exit_code -eq 0 ]; then
      break
    fi
    if echo "$content" | grep -q "99991400\|99991429\|429"; then
      warn "Rate limited, waiting ${DELAY_RETRY}s..."
      sleep "$DELAY_RETRY"
      retry=$((retry + 1))
    else
      fail "Fetch failed: $filename ($content)"
      stat_inc fail
      return 1
    fi
  done

  # Step 2: Extract image tokens
  local image_tokens
  image_tokens=$(echo "$content" | perl -ne 'print "$1\n" while /<image token="([^"]+)"/g')

  # Step 3: Extract file tokens and names
  local file_entries
  file_entries=$(echo "$content" | perl -ne 'print "$1|$2\n" while /<file token="([^"]+)" name="([^"]+)"\/>/g')

  # Step 4: Download images
  if [ -n "$image_tokens" ]; then
    local assets_dir="$out_dir/assets"
    mkdir -p "$assets_dir"

    echo "$image_tokens" | while IFS= read -r token; do
      [ -z "$token" ] && continue
      # Skip if already downloaded
      if ls "$assets_dir/${token}".* >/dev/null 2>&1; then
        continue
      fi

      local dl_result
      dl_result=$(cd "$assets_dir" && lark-cli docs +media-download --token "$token" --output "./$token" --overwrite 2>&1)
      if echo "$dl_result" | grep -q '"ok": true'; then
        stat_inc imgs
      else
        warn "Image download failed: $token"
        stat_inc fail
      fi
      sleep "$DELAY_MEDIA"
    done
  fi

  # Step 5: Download file attachments (videos etc.)
  if [ -n "$file_entries" ]; then
    local assets_dir="$out_dir/assets"
    mkdir -p "$assets_dir"

    echo "$file_entries" | while IFS='|' read -r token fname; do
      [ -z "$token" ] && continue
      if [ -f "$assets_dir/$fname" ]; then
        continue
      fi

      info "  File: $fname"
      local dl_result
      dl_result=$(cd "$assets_dir" && lark-cli docs +media-download --token "$token" --output "./$fname" --overwrite 2>&1)
      if echo "$dl_result" | grep -q '"ok": true'; then
        stat_inc files
      else
        warn "File download failed: $fname ($token)"
        stat_inc fail
      fi
      sleep "$DELAY_MEDIA"
    done
  fi

  # Step 6: Convert to clean markdown
  local final="$content"

  # Replace <image> tags — first try to match actual downloaded file with extension
  final=$(echo "$final" | perl -e '
    my $dir = "'"$out_dir"'/assets";
    while (<STDIN>) {
      s{<image token="([^"]+)"[^/]*/?>}{
        my $t = $1;
        my @f = glob("$dir/$t.*");
        my $fname = @f ? (split("/", $f[0]))[-1] : $t;
        "![image](assets/$fname)";
      }ge;
      print;
    }
  ')

  # Replace <file> tags with links
  final=$(echo "$final" | perl -pe 's|<file token="[^"]+" name="([^"]+)"/>|[📎 $1](assets/$1)|g')

  # Clean layout tags
  final=$(echo "$final" | perl -pe '
    s/<grid[^>]*>//g; s/<\/grid>//g;
    s/<column[^>]*>//g; s/<\/column>//g;
    s/<view[^>]*>//g; s/<\/view>//g;
    s/<add-ons[^>]*\/>//g;
    s/<sub-page-list[^>]*\/>//g;
  ')

  # Remove excessive blank lines
  final=$(echo "$final" | perl -0pe 's/\n{4,}/\n\n\n/g')

  echo "$final" > "$md_file"
  stat_inc docs
  ok "$filename → $md_file"
}

# ── 主流程 ────────────────────────────────────────
usage() {
  echo "Usage:"
  echo "  lark-download.sh <output_dir> <url_or_token> [url_or_token...]"
  echo "  lark-download.sh <output_dir> --wiki-space <space_id> [--parent <node_token>]"
  echo ""
  echo "Examples:"
  echo "  lark-download.sh ./docs https://feishu.cn/docx/ABC123"
  echo "  lark-download.sh ./docs https://feishu.cn/wiki/XYZ789"
  echo "  lark-download.sh ./wiki-export --wiki-space 7586579846541642965"
  exit 1
}

[ $# -lt 2 ] && usage

OUTPUT_DIR="$1"
shift
mkdir -p "$OUTPUT_DIR"

# Wiki space mode
if [ "$1" = "--wiki-space" ]; then
  shift
  SPACE_ID="$1"
  shift
  PARENT_TOKEN=""
  if [ "${1:-}" = "--parent" ]; then
    shift
    PARENT_TOKEN="$1"
    shift
  fi

  info "Crawling wiki space: $SPACE_ID"
  [ -n "$PARENT_TOKEN" ] && info "Starting from node: $PARENT_TOKEN"

  # Collect all nodes first
  NODES_FILE=$(mktemp)
  walk_wiki_tree "$SPACE_ID" "$PARENT_TOKEN" "." > "$NODES_FILE"
  NODE_COUNT=$(wc -l < "$NODES_FILE" | tr -d ' ')
  info "Found $NODE_COUNT documents"
  echo ""

  # Download each
  IDX=0
  while IFS='|' read -r obj_token rel_path title has_child node_token sid; do
    IDX=$((IDX + 1))
    info "[$IDX/$NODE_COUNT] $title"
    download_doc "$obj_token" "$OUTPUT_DIR/$rel_path" "$title"
    sleep "$DELAY_FETCH"
  done < "$NODES_FILE"
  rm -f "$NODES_FILE"

else
  # Single/batch URL mode
  for url in "$@"; do
    token=$(extract_token "$url")
    url_type=$(detect_type "$url")

    if [ "$url_type" = "wiki" ]; then
      # Resolve wiki node to get obj_token and title
      info "Resolving wiki node: $token"
      node_info=$(resolve_wiki_node "$token")
      obj_token=$(echo "$node_info" | perl -ne 'print $1 if /"obj_token"\s*:\s*"([^"]+)"/')
      title=$(echo "$node_info" | perl -ne 'print $1 if /"title"\s*:\s*"([^"]+)"/')
      has_child=$(echo "$node_info" | perl -ne 'print $1 if /"has_child"\s*:\s*(true|false)/')
      space_id=$(echo "$node_info" | perl -ne 'print $1 if /"space_id"\s*:\s*"([^"]+)"/')

      if [ -z "$obj_token" ]; then
        fail "Could not resolve wiki token: $token"
        stat_inc fail
        continue
      fi

      # 安全文件名
      safe_title=$(echo "$title" | perl -pe 's/[\/\\:*?"<>|]/-/g')

      # Download the node itself
      download_doc "$obj_token" "$OUTPUT_DIR" "$safe_title"
      sleep "$DELAY_FETCH"

      # If it has children, crawl them too
      if [ "$has_child" = "true" ]; then
        info "Node has children, crawling subtree..."
        NODES_FILE=$(mktemp)
        walk_wiki_tree "$space_id" "$token" "$safe_title" > "$NODES_FILE"
        while IFS='|' read -r child_obj child_path child_title child_has_child child_node child_sid; do
          download_doc "$child_obj" "$OUTPUT_DIR/$child_path" "$child_title"
          sleep "$DELAY_FETCH"
        done < "$NODES_FILE"
        rm -f "$NODES_FILE"
      fi

    else
      # Direct docx token
      info "Downloading document: $token"
      title_response=$(lark-cli docs +fetch --doc "$token" --as "$IDENTITY" --format json 2>&1 | perl -ne 'print $1 if /"title"\s*:\s*"([^"]+)"/' | head -1)
      safe_title="${title_response:-$token}"
      safe_title=$(echo "$safe_title" | perl -pe 's/[\/\\:*?"<>|]/-/g')
      download_doc "$token" "$OUTPUT_DIR" "$safe_title"
    fi
    sleep "$DELAY_FETCH"
  done
fi

# ── 输出统计 ──────────────────────────────────────
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
read -r STAT_DOCS STAT_IMGS STAT_FILES STAT_FAIL < "$STAT_FILE"
ok "Download complete!"
echo "  Documents: $STAT_DOCS"
echo "  Images:    $STAT_IMGS"
echo "  Files:     $STAT_FILES"
[ "$STAT_FAIL" -gt 0 ] 2>/dev/null && fail "  Failed:    $STAT_FAIL"
echo "  Output:    $OUTPUT_DIR"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
rm -f "$STAT_FILE"
