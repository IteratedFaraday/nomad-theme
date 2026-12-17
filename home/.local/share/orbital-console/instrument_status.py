#!/usr/bin/env python3
"""Local, read-only instruments. Missing sensors remain unknown."""
from pathlib import Path
import json
import os
import time


def read_text(path):
    try:
        return Path(path).read_text().strip()
    except OSError:
        return None


def number(path):
    try:
        return float(read_text(path))
    except (TypeError, ValueError):
        return None


def cpu_ticks():
    try:
        values = [int(x) for x in Path('/proc/stat').read_text().splitlines()[0].split()[1:9]]
        if len(values) < 5:
            return None
        total = sum(values)
        return {'busy': total - values[3] - values[4], 'total': total}
    except (OSError, ValueError, IndexError):
        return None


def memory():
    try:
        values = {}
        for line in Path('/proc/meminfo').read_text().splitlines():
            key, value = line.split(':', 1)
            values[key] = int(value.split()[0]) * 1024
        total, available = values['MemTotal'], values['MemAvailable']
        if total <= 0 or not 0 <= available <= total:
            return None
        used = total - available
        return {'used_gib': round(used / 2**30, 1), 'total_gib': round(total / 2**30, 1), 'percent': round(used / total * 100, 1)}
    except (OSError, ValueError, KeyError, IndexError):
        return None


def temperature():
    candidates = []
    for device in Path('/sys/class/hwmon').glob('hwmon*'):
        if read_text(device / 'name') not in ('coretemp', 'k10temp', 'zenpower', 'cpu_thermal'):
            continue
        for sensor in device.glob('temp*_input'):
            value = number(sensor)
            if value is not None and 0 < value < 150000:
                candidates.append(value / 1000)
    if not candidates:
        for zone in Path('/sys/class/thermal').glob('thermal_zone*'):
            if read_text(zone / 'type') not in ('x86_pkg_temp', 'cpu-thermal', 'cpu_thermal'):
                continue
            value = number(zone / 'temp')
            if value is not None and 0 < value < 150000:
                candidates.append(value / 1000)
    return round(max(candidates)) if candidates else None


def battery():
    for device in sorted(Path('/sys/class/power_supply').glob('*')):
        if read_text(device / 'type') != 'Battery':
            continue
        capacity = number(device / 'capacity')
        if capacity is not None and 0 <= capacity <= 100:
            return {'percent': round(capacity), 'status': read_text(device / 'status') or 'Unknown'}
    return None


def disk():
    try:
        stat = os.statvfs('/')
        total = stat.f_blocks * stat.f_frsize
        if total <= 0:
            return None
        used = (stat.f_blocks - stat.f_bfree) * stat.f_frsize
        available = stat.f_bavail * stat.f_frsize
        return {'percent': round(used / total * 100, 1), 'free_gib': round(available / 2**30, 1), 'total_gib': round(total / 2**30, 1)}
    except OSError:
        return None


def main():
    print(json.dumps({'cpu': cpu_ticks(), 'memory': memory(), 'temperature': temperature(), 'battery': battery(), 'disk': disk(), 'checked': time.time()}, separators=(',', ':')))


if __name__ == '__main__':
    main()
