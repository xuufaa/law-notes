#!/usr/bin/env bash
# =====================================
# 🧭 Hugo law-notes 博客自动新建文章脚本
# 作者: xuufaa
# 更新时间: 2026-12-25
# =====================================

set -euo pipefail

export LANG=zh_CN.UTF-8
export LC_ALL=zh_CN.UTF-8
export LC_CTYPE=zh_CN.UTF-8

POSTS_DIR="content/posts"

is_exit_cmd() {
  local lower
  lower=$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')
  [ "$lower" = "exit" ] || [ "$lower" = "quit" ]
}

DIRS=()
while IFS= read -r dir; do
  [ -n "$dir" ] && DIRS+=("$dir")
done < <(find "$POSTS_DIR" -mindepth 1 -maxdepth 1 -type d | sort)

if [ "${#DIRS[@]}" -eq 0 ]; then
  echo "❌ 未找到任何学科目录: $POSTS_DIR"
  exit 1
fi

echo "📂 请选择要写入的学科目录（输入序号，输入 exit 退出）:"
i=1
for dir in "${DIRS[@]}"; do
  printf "  %d) %s\n" "$i" "$(basename "$dir")"
  i=$((i + 1))
done

SUBJECT=""
while true; do
  read -r -p "#? " CHOICE
  if is_exit_cmd "$CHOICE"; then
    echo "👋 已取消新建博客。"
    exit 0
  fi
  if [[ "$CHOICE" =~ ^[0-9]+$ ]] && [ "$CHOICE" -ge 1 ] && [ "$CHOICE" -le "${#DIRS[@]}" ]; then
    SUBJECT="$(basename "${DIRS[$((CHOICE - 1))]}")"
    break
  fi
  echo "⚠️ 请输入 1-${#DIRS[@]} 之间的序号，或输入 exit 退出。"
done

TARGET_DIR="$POSTS_DIR/$SUBJECT"

read -e -p "📝 请输入文章标题（中文，输入 exit 退出）: " TITLE
if is_exit_cmd "$TITLE"; then
  echo "👋 已取消新建博客。"
  exit 0
fi
if [ -z "${TITLE// }" ]; then
  echo "❌ 标题不能为空。"
  exit 1
fi

read -e -p "📚 请输入系列名称（如：李建伟系列，可留空，输入 exit 退出）: " SERIES
if is_exit_cmd "$SERIES"; then
  echo "👋 已取消新建博客。"
  exit 0
fi

read -e -p "🔖 请输入标签（多个用英文逗号分隔，输入 exit 退出）: " TAGS
if is_exit_cmd "$TAGS"; then
  echo "👋 已取消新建博客。"
  exit 0
fi

SLUG=$(printf '%s' "$TITLE" | LANG=C iconv -c -t ascii//TRANSLIT 2>/dev/null | sed 's/[[:space:]]\+/-/g' | sed 's/[^a-zA-Z0-9_-]//g' | tr 'A-Z' 'a-z')
[ -z "$SLUG" ] && SLUG="note"

TIMESTAMP=$(date +"%Y-%m-%d-%H-%M")
DATE=$(date +"%Y-%m-%dT%H:%M:%S+08:00")

FILENAME="${TIMESTAMP}-${SUBJECT}-${SLUG}.md"
FULL_PATH="$TARGET_DIR/$FILENAME"

if [ -n "${TAGS// }" ]; then
  FORMATTED_TAGS=$(printf '%s' "$TAGS" | sed -E 's/[[:space:]]*,[[:space:]]*/", "/g; s/^/"/; s/$/"/')
else
  FORMATTED_TAGS=""
fi

cat <<EOF > "$FULL_PATH"
---
title: "$TITLE"
date: $DATE
draft: false
series: ["$SERIES"]
categories: ["$SUBJECT"]
tags: [$FORMATTED_TAGS]
description: "简短说明，如：${TITLE}精要整理"
---

## 📘 $TITLE

> 🗓 创建时间：$(date +"%Y年%m月%d日 %H:%M")  
> 📂 分类：$SUBJECT  
> ✍️ 系列：$SERIES  

---

### 一、导言 · 主要内容 · 重难点

（在这里撰写正文开头，可包含学习缘起、章节概览、老师观点等。）

---

### 二、主要内容摘录

（摘录或整理书中重点、案例、法条逻辑。）

---

### 三、个人理解与笔记

（写下你的理解、记忆方法、考点提炼、知识图谱思维。）

---

### 四、延伸阅读 / 参考资料

- 相关法条或参考资料  

---

✅ **保存后执行以下命令以更新博客：**

\`\`\`bash
hugo --minify
git add .
git commit -m "add: $TITLE"
git push origin main
\`\`\`
EOF

echo "✅ 已创建: $FULL_PATH"
echo "🕒 时间戳: $DATE"
