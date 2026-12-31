#!/usr/bin/env bash
# System health monitor: warns when CPU, memory, disk or process count is too high
CPU_LIMIT=80
MEM_LIMIT=80
DISK_LIMIT=80
PROC_LIMIT=500
LOG=system_health.log

log() { echo "$(date '+%F %T') $1" | tee -a "$LOG"; }

check() {   # name value limit
  if [ "$2" -gt "$3" ]; then
    log "ALERT: $1 is $2 (limit $3)"
  else
    log "OK: $1 is $2"
  fi
}

# CPU usage measured over 1 second from /proc/stat
read -r _ u n s i w q sq st _ < /proc/stat
t1=$((u+n+s+i+w+q+sq+st)); i1=$((i+w))
sleep 1
read -r _ u n s i w q sq st _ < /proc/stat
t2=$((u+n+s+i+w+q+sq+st)); i2=$((i+w))
cpu=$(( 100 * ((t2-t1) - (i2-i1)) / (t2-t1) ))

mem=$(free | awk '/^Mem:/ {printf "%d", ($2-$7)*100/$2}')
disk=$(df -P / | awk 'NR==2 {gsub("%",""); print $5}')
procs=$(ps -e --no-headers | wc -l)

check "CPU %" "$cpu" "$CPU_LIMIT"
check "Memory %" "$mem" "$MEM_LIMIT"
check "Disk %" "$disk" "$DISK_LIMIT"
check "Process count" "$procs" "$PROC_LIMIT"

log "Top 5 processes by CPU:"
ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6 | tee -a "$LOG"
