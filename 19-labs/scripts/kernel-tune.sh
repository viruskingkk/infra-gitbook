#!/usr/bin/env bash
set -Eeuo pipefail
umask 077

usage() {
    cat <<'HELP'
用法
  bash kernel-tune.sh check
  sudo bash kernel-tune.sh apply backlog SOMAXCONN SYN_BACKLOG
  sudo bash kernel-tune.sh apply conntrack MAX_ENTRIES
  sudo bash kernel-tune.sh rollback /var/lib/kernel-tune/change.XXXXXXXX
HELP
}

check() {
    uname -r
    sysctl net.core.somaxconn net.ipv4.tcp_max_syn_backlog
    for key in net.netfilter.nf_conntrack_count net.netfilter.nf_conntrack_max; do
        sysctl "$key" 2>/dev/null || :
    done
    if command -v nstat >/dev/null; then
        nstat -az TcpExtListenOverflows TcpExtListenDrops TcpExtSyncookiesSent
    fi
    if command -v ss >/dev/null; then ss -lnt; fi
}

require_root() {
    if (( EUID != 0 )); then
        echo '這個操作需要 root 權限。' >&2
        exit 1
    fi
}

validate_entry() {
    local key=$1 value=$2
    case "$key" in
        net.core.somaxconn|net.ipv4.tcp_max_syn_backlog|net.netfilter.nf_conntrack_max) ;;
        *) return 1 ;;
    esac
    [[ $value =~ ^[1-9][0-9]{0,9}$ ]] && (( value <= 2147483647 ))
}

restore_snapshot() {
    local snapshot=$1 key previous target extra current failed=0
    while read -r key previous target extra; do
        if ! validate_entry "$key" "$previous" ||
           ! validate_entry "$key" "$target" || [[ -n $extra ]]; then
            echo "快照格式錯誤：$snapshot" >&2
            return 1
        fi
        if ! current=$(sysctl -n "$key"); then
            failed=1
        elif [[ $current == "$previous" ]]; then
            continue
        elif [[ $current == "$target" ]]; then
            sysctl -w "$key=$previous" || failed=1
        else
            echo "略過 $key，現值 $current 已被其他操作修改。" >&2
            failed=1
        fi
    done < "$snapshot/values.tsv"
    return "$failed"
}

case "${1:-}" in
    check) [[ $# == 1 ]] || { usage; exit 2; }; check; exit ;;
    apply)
        case "${2:-}" in
            backlog)
                [[ $# == 4 ]] || { usage; exit 2; }
                keys=(net.core.somaxconn net.ipv4.tcp_max_syn_backlog)
                targets=("$3" "$4")
                ;;
            conntrack)
                [[ $# == 3 ]] || { usage; exit 2; }
                keys=(net.netfilter.nf_conntrack_max)
                targets=("$3")
                ;;
            *) usage; exit 2 ;;
        esac
        ;;
    rollback) [[ $# == 2 ]] || { usage; exit 2; } ;;
    *) usage; exit 2 ;;
esac

require_root
state_dir=/var/lib/kernel-tune
install -d -m 0700 "$state_dir"
exec 9>"$state_dir/.lock"
flock -n 9 || { echo '已有調優或回復作業在執行。' >&2; exit 1; }

if [[ $1 == rollback ]]; then
    snapshot=$2
    name=${snapshot#"$state_dir/"}
    if [[ $snapshot != "$state_dir/$name" || ! $name =~ ^change\.[[:alnum:]]{8}$ ||
          ! -s $snapshot/values.tsv ]]; then
        echo '請提供腳本產生的快照目錄。' >&2
        exit 2
    fi
    restore_snapshot "$snapshot"
    exit
fi

entries=()
for i in "${!keys[@]}"; do
    key=${keys[i]}
    target=${targets[i]}
    validate_entry "$key" "$target" || { echo "$key 數值無效。" >&2; exit 2; }
    previous=$(sysctl -n "$key")
    validate_entry "$key" "$previous" || { echo "$key 現值無效。" >&2; exit 1; }
    if (( target < previous )); then
        echo "$key 目前為 $previous，這個腳本只做調高。" >&2
        exit 2
    fi
    entries+=("$key $previous $target")
done

snapshot=$(mktemp -d "$state_dir/change.XXXXXXXX")
printf '%s\n' "${entries[@]}" > "$snapshot/values.tsv"
echo "快照目錄：$snapshot"

for i in "${!keys[@]}"; do
    key=${keys[i]}
    target=${targets[i]}
    if ! sysctl -w "$key=$target" ||
       ! current=$(sysctl -n "$key") || [[ $current != "$target" ]]; then
        echo "套用或讀回失敗，回復快照：$snapshot" >&2
        restore_snapshot "$snapshot" || echo '部分參數需要人工核對。' >&2
        exit 1
    fi
done

echo "回復指令：sudo bash kernel-tune.sh rollback $snapshot"
