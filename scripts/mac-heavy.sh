#!/usr/bin/env bash
# Top procesos por memoria: PID|MEM%|NOMBRE
ps -eo pid=,%mem=,comm= -m 2>/dev/null | head -12 | awk '{printf "%s|%s|%s\n",$1,$2,$3}'