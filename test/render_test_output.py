"""Render selected, unmodified test-output lines as a readable README figure."""
from html import escape
from pathlib import Path
import re

root = Path(__file__).resolve().parents[1]
gate = (root / 'test/output/integer-gate.log').read_text()
operators = (root / 'test/output/integer-operators.log').read_text()
gate = re.sub(r'\x1b\[[0-9;]*m', '', gate)
lines = gate.splitlines()
known = [line.strip() for line in lines if line.startswith('PASS ') and 'C(hex):' in line]
rows = [line.strip() for line in lines if '** test.' in line]
header = next(line.strip() for line in lines if '** TEST ' in line and 'STATUS' in line)
summary = [line.strip() for line in lines if '** TESTS=' in line]
exhaustive = [line.strip() for line in operators.splitlines() if line.startswith('PASS all ')]
assert len(known) == 5 and len(rows) == 4
assert len(summary) == 1 and 'TESTS=4 PASS=4 FAIL=0 SKIP=0' in summary[0]
assert all('PASS' in row for row in rows)
assert exhaustive == ['PASS all 65536 operand pairs for each 8-bit modular operator']
body = known + [''] + [header] + rows + [''] + summary + [''] + exhaustive
width = max(1000, 34 + 9 * max(map(len, body)))
height = 110 + 25 * len(body)
svg = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" viewBox="0 0 {width} {height}" role="img">',
       '<title>Integer Design02 passing test output</title>',
       '<desc>Actual known-answer outputs and the four-test gate regression summary, followed by exhaustive RTL multiply and add results.</desc>',
       f'<rect width="{width}" height="{height}" rx="10" fill="#101820"/>',
       '<text x="24" y="35" font-family="DejaVu Sans,Arial,sans-serif" font-size="22" fill="#f0f5f7">Integer Design02 — test output</text>',
       '<text x="24" y="63" font-family="DejaVu Sans,Arial,sans-serif" font-size="15" fill="#9baeba">Routed SKY130 gate simulation · exhaustive RTL arithmetic</text>']
for i, line in enumerate(body):
    svg.append(f'<text x="24" y="{100 + 25*i}" font-family="DejaVu Sans Mono,monospace" font-size="14" xml:space="preserve" fill="#a8e4b2">{escape(line)}</text>')
svg.append('</svg>')
(root / 'docs/integer-testbench.svg').write_text('\n'.join(svg)+'\n')
print('Rendered actual integer gate and operator results to docs/integer-testbench.svg')
