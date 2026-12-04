#!/usr/bin/env python3
"""CS-522: lecture/recitation slides linked from the schedule table in the course README."""

import json
import re
import urllib.request

README = 'https://raw.githubusercontent.com/pocs-epfl/public/main/README.md'

text = urllib.request.urlopen(README, timeout=60).read().decode()
for line in re.sub(r'<!--.*?-->', '', text, flags=re.S).splitlines():
    if not (m := re.match(r'\|\s*_Wk(\d+)_', line)):
        continue
    slides = 0
    for label, url in re.findall(r'\[([^\[\]]+)\]\((https://drive\.google\.com/[^\s)]+)\)', line):
        if label == 'MCQs':
            continue
        if label == 'slides':
            slides += 1
            label = 'Lecture slides' if slides == 1 else 'Recitation slides'
        print(json.dumps({'url': url, 'dest': f'CS-522/Week {int(m[1]):02d}/{label}.pdf'}))
