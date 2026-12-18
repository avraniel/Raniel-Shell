"""Read-only Linux metrics stream. Missing sensors are reported as null."""
import json
from pathlib import Path
import time


def cpu():
    fields = list(map(int, Path('/proc/stat').read_text().splitlines()[0].split()[1:9]))
    return sum(fields), sum(fields[3:5])


def temperature():
    for zone in Path('/sys/class/thermal').glob('thermal_zone*'):
        try:
            if (zone / 'type').read_text().strip() in ('x86_pkg_temp', 'cpu-thermal', 'cpu_thermal'):
                return round(int((zone / 'temp').read_text()) / 1000)
        except (OSError, ValueError):
            continue
    for hw in Path('/sys/class/hwmon').glob('hwmon*'):
        try:
            if (hw / 'name').read_text().strip() in ('coretemp', 'k10temp', 'zenpower'):
                return round(int((hw / 'temp1_input').read_text()) / 1000)
        except (OSError, ValueError):
            continue
    return None


if __name__ == '__main__':
    total, idle = cpu()
    time.sleep(0.18)
    while True:
        new_total, new_idle = cpu()
        usage = 100 * (1 - (new_idle - idle) / max(1, new_total - total))
        total, idle = new_total, new_idle
        memory = {line.split(':')[0]: int(line.split()[1])
                  for line in Path('/proc/meminfo').read_text().splitlines()}
        capacity = memory['MemTotal']
        used = capacity - memory['MemAvailable']
        print(json.dumps(dict(cpu=round(max(0, min(100, usage))), temp=temperature(),
                              ram=round(100 * used / capacity), gib=round(used / 1048576, 1))),
              flush=True)
        time.sleep(1.5)
