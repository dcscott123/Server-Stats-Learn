#!/bin/bash

#-----------------------------------------------Functions----------------------------------------------------------

get_header() {
    echo "Server Stats Report:"
    echo "Hostname: $(hostname)"
    echo "Date:     $(date '+%Y-%m-%d %H:%M:%S')"
    echo "Uptime:   $(uptime -p)"
}

#Displays CPU usage in %
show_cpu_usage(){   
    echo "Cpu Usage:"
    mpstat 1 1 | awk '$NF ~ /^[0-9.]+$/ && /all/ { printf "%.1f%% used\n", 100 - $NF }' | head -1
}

#Displays Memory usage in %
show_memory_usage() {
    pct=$(free -m | awk 'NR==2 { printf "%.2f", $3*100/$2 }')
    free -h | awk -v p="$pct" 'NR==2 { printf "Memory Usage: %s/%s (%s%%)\n", $3, $2, p }'
}

#Displays disk usage and shows warning message if over 90%
show_disk_usage() {
    echo "Disk Usage:"
    df -hP -x tmpfs -x devtmpfs -x squashfs -x overlay | awk 'NR>1 {
        use = $5 + 0                      # "42%" becomes 42
        flag = (use >= 90) ? "  <-- WARNING" : ""
        printf "%-20s %5s/%-5s (%s)%s\n", $6, $3, $2, $5, flag
    }'
}

#Finds top 5 CPU and Memory processes
show_top_processes(){
    echo "Top 5 processes using CPU:"
    top -bn1 -o %CPU |awk '/PID/ {found=1} found' | head -n 6
    spacer
    echo "Top 5 processes using Memory:"
    top -bn1 -o %MEM |awk '/PID/ {found=1} found' | head -n 6
}

#Added to increase readability
spacer(){
    printf '\n%s\n\n' "--------------------------------------------------------"
}

#-----------------------------------------------Output----------------------------------------------------------

#Loops in spacer between outputs
for fn in get_header show_cpu_usage show_memory_usage show_disk_usage show_top_processes; do
    "$fn"
    spacer
done