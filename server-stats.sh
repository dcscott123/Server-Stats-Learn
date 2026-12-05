#!/bin/bash

#-----------------------------------------------Functions----------------------------------------------------------

#Displays CPU usage in %
get_cpu_usage(){   
    echo "Cpu Usage"
    mpstat 1 1 | awk '$NF ~ /^[0-9.]+$/ && /all/ { printf "%.1f%% used\n", 100 - $NF }' | head -1
}

#Displays Memory usage in %
get_memory_usage() {
    pct=$(free -m | awk 'NR==2 { printf "%.2f", $3*100/$2 }')
    free -h | awk -v p="$pct" 'NR==2 { printf "Memory Usage: %s/%s (%s%%)\n", $3, $2, p }'
}

#Displays disk usage and shows warning message if over 90%
get_disk_usage() {
    echo "Disk Usage:"
    df -hP -x tmpfs -x devtmpfs -x squashfs -x overlay | awk 'NR>1 {
        use = $5 + 0                      # "42%" becomes 42
        flag = (use >= 90) ? "  <-- WARNING" : ""
        printf "%-20s %5s/%-5s (%s)%s\n", $6, $3, $2, $5, flag
    }'
}

#Finds top 5 CPU and Memory processes
get_top(){
    echo "Top 5 processes using CPU:"
    top -bn1 -o %CPU |awk '/PID/ {found=1} found' | head -n 6
    spacer
    echo "Top 5 processes using Memory:"
    top -bn1 -o %MEM |awk '/PID/ {found=1} found' | head -n 6
}

#Added to increase readability
spacer(){
    echo "
    --------------------------------------------------------
    "
}

#-----------------------------------------------Output----------------------------------------------------------

#Loops in spacer between outputs
for fn in get_cpu_usage get_memory_usage get_disk_usage get_top; do
    "$fn"
    spacer
done