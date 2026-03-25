#!/bin/bash
# By Yule
set -euo pipefail

# 设置优先获取的语言, 如不存在或空将回退到默认
lang="zh-CN"

sdir="$(dirname "$(readlink -f "$0")")"
cd "$sdir"
sha256sum "$sdir/sha256sum" || exit 1

dist_dir="$sdir/dist"
apks_path="${dist_dir}/ApksPath.csv"
apks_label="${dist_dir}/ApksLabel.json"

red='\033[0;31m'
green='\033[0;32m'
yellow='\033[0;33m'
blue='\033[0;34m'
purple='\033[0;35m'
cyan='\033[0;36m'
nc='\033[0m'
bold='\033[1m'

op() {
    echo -e "$1"
}

# 设置环境
SETUP() {
    op "${cyan}设置环境...${nc}"
    chmod 755 "$sdir/lib64/libaapt2.so" "$sdir/bin/aapt2"
    export PATH="$sdir/bin:$PATH"
    export LD_LIBRARY_PATH="$sdir/lib64:$LD_LIBRARY_PATH"
    mkdir -p "$dist_dir"
}

# 提取 APK 路径
GET_APK_PATH() {
    op "${cyan}正在提取 APK 路径...${nc}"
    echo "Package Name,APK Path" > "$apks_path"

    pm list packages -f -3 | cut -f2 -d':' | while IFS= read -r line; do
        pkg="${line##*=}"         # 取等号后的包名
        path="${line%"=$pkg"}"    # 去掉等号和包名
        echo "${pkg},${path}"
    done >> "$apks_path"
}

# 获取 Label
GET_LABEL() {
    local packagename apkpath label count number
    echo "{}" > "$apks_label"
    
    number=$(tail -n +2 "$apks_path" | wc -l)

    op "${cyan}正在使用 AAPT2 获取应用名...${nc}"
    op "${purple}开始处理 $number 个应用${nc}"
    count=0

    while IFS= read -r line; do
        ((++count))
        packagename=$(echo "$line" | cut -f1 -d',')
        apkpath=$(echo "$line" | cut -f2 -d',')

        # aapt2 逻辑
        # 对 aapt2 的结果清洗
        label=$(aapt2 dump badging "$apkpath" 2>/dev/null | grep -E "application-label(-${lang})?:" | tail -n1 | cut -f2 -d':' || true) && \
        label="${label#\'}" && label="${label%\'}" && label="${label#\'}" && label="${label%\'}" && \
        label=$(echo "$label" | xargs)

        # 若为空则跳过
        if [[ -z "$label" || "$label" == "null" || "$label" == "''" || "$label" == '""' ]]; then
            printf "${yellow}%-7s %-35s [跳过: 标签 N/A]${nc}\n" "${count}/${number}" "$packagename"
            continue
        fi

        # jq 逻辑, 构造 json
        if jq --arg pkg "$packagename" --arg lbl "$label" \
           '. + {($pkg): $lbl}' "$apks_label" > "${apks_label}.tmp" 2>/dev/null; then
            mv "${apks_label}.tmp" "$apks_label"
            printf "${green}%-7s %-40s %s${nc}\n" "${count}/${number}" "$packagename" "$label"
        else
            printf "${red}%-7s %-40s [失败: 写入 JSON 异常]${nc}\n" "${count}/${number}" "$packagename"
        fi

    done < <(tail -n +2 "$apks_path")
    
    op "\n${green}${bold}处理完成！${nc}"
    op "${blue}结果文件: $apks_label${nc}"
}


MAIN() {
    SETUP
    GET_APK_PATH
    GET_LABEL
}

MAIN
