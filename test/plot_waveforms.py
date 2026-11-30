"""Draw the actual timing changes and label only bus values present in the VCD."""
from pathlib import Path
from html import escape
from reference import matrix, DESIGN, BYTE_LABEL

folder = Path(__file__).resolve().parents[1] / 'docs/waveforms'
if DESIGN == 'fp8':
    folder /= 'fp8'
events = {}
ids = {}
for line in (folder / 'matrices.vcd').read_text().splitlines():
    if line.startswith('$var'):
        _, _, size, key, name, *_ = line.split()
        ids[key] = name
        events[name] = []
    elif line.startswith('#'):
        t = int(line[1:]) / 1000  # the Icarus dump uses 1 ps
    elif line.startswith('b'):
        bits, key = line[1:].split()
        events[ids[key]].append((t, None if 'x' in bits or 'z' in bits else int(bits, 2)))
    elif line and line[0] in '01xz' and line[1:] in ids:
        events[ids[line[1:]]].append((t, int(line[0]) if line[0] in '01' else None))
assert '\t1ps\n' in (folder / 'matrices.vcd').read_text()
def val(name, time):
    return next(v for ts, v in reversed(events[name]) if ts <= time)

# Start each trace where WRITE goes high. End the view before the next reset.
starts = [ts for ts,v in events['uio_in'] if v == 1]
assert len(starts) == 2
for name,start in zip(('identity','random'), starts):
    left, right = -25, 2100
    def spans(signal, convert=lambda v: v):
        value = convert(val(signal, start + left))
        begin = left
        for ts, raw in events[signal]:
            rel = ts - start
            if not left < rel < right: continue
            new = convert(raw)
            if new != value:
                yield begin, rel, value
                begin, value = rel, new
        yield begin, right, value
    clk = list(spans('clk'))
    rising = [a for a,b,v in clk if v == 1]
    write_edges = [e for e in rising if val('uio_in', start+e-.001) & 1 and val('uio_out',start+e-.001) & 0x40]
    frame=[val('ui_in',start+e) for e in write_edges]
    assert len(frame)==8
    sel = list(spans('uio_in',lambda v:(v>>1)&3))
    valid_at = next(a for a,b,v in spans('uio_out',lambda v: v>>7) if v)
    after = [e for e in rising if write_edges[-1] < e <= valid_at]
    assert len(after)==7
    selections=[(max(a,valid_at),b,s) for a,b,s in sel if b>valid_at]
    assert [s for _,_,s in selections]==list(range(4))
    out=[val('uo_out',start+(a+b)/2) for a,b,s in selections]
    a11,a21,b11,b12,a12,a22,b21,b22=frame
    A=[[a11,a12],[a21,a22]]
    B=[[b11,b12],[b21,b22]]
    assert matrix(A,B)==out

    x0,x1=130,1128
    def x(ns): return x0+(ns-left)*(x1-x0)/(right-left)
    src=['<svg xmlns="http://www.w3.org/2000/svg" width="1152" height="407" viewBox="0 0 1152 407" role="img">',
         f'<title>{name.capitalize()} matrix multiplication on the routed SKY130 netlist</title>',
         f'<desc>Pin transitions from Icarus Verilog. Matrix entries and data buses are hexadecimal {DESIGN} bytes. Times are relative to the first write.</desc>',
         '<style>text{font-family:DejaVu Sans,Arial,sans-serif;fill:#202e3c}.mono{font-family:DejaVu Sans Mono,monospace}.bus{font-family:DejaVu Sans Mono,monospace;font-weight:600}</style>',
         '<rect width="1152" height="407" fill="#ffffff"/>']
    def text(xp,yp,s,size=14,anchor='start',cls='',color=None,weight=None):
        style=(f'fill:{color};' if color else '')+(f'font-weight:{weight}' if weight else '')
        src.append(f'<text x="{xp:.2f}" y="{yp:.2f}" text-anchor="{anchor}" class="{cls}" style="{style}" font-size="{size}">{escape(str(s))}</text>')
    def path(d,col,width=1.5,fill='none',extra=''):
        src.append(f'<path d="{d}" fill="{fill}" stroke="{col}" stroke-width="{width}" {extra}/>')
    def line(ax,ay,bx,by,col,width=1,extra=''):
        path(f'M {ax:.2f},{ay:.2f} L {bx:.2f},{by:.2f}',col,width,extra=extra)
    ink='#273c4b'
    blue='#185b91'
    green='#11674d'
    def draw_matrix(xp,label,values,color):
        text(xp,42,label,18,weight=600)
        xp+=28
        path(f'M{xp+5},12 h-5 v43 h5 M{xp+77},12 h5 v43 h-5',color)
        for row in range(2):
            for col in range(2):
                text(xp+22+37*col,29+21*row,f'{values[row][col]:02X}',17,'middle','bus',color)
    draw_matrix(25,'A',A,blue)
    text(153,41,'×',22,'middle')
    draw_matrix(180,'B',B,blue)
    text(309,41,'=',21,'middle')
    draw_matrix(335,'C',[out[:2],out[2:]],green)
    text(1128,40,BYTE_LABEL,15,'end',color='#536675')
    line(23,67,1128,67,'#ccd7de')
    ys={'CLK':128,'WRITE':158,'UI[7:0]':189,'READY':238,'VALID':267,'SELECT':300,'UO[7:0]':334}
    for label,y in ys.items(): text(22,y+5,label,16,cls='mono')
    for tick in range(0,2001,500):
        line(x(tick),113,x(tick),359,'#dfe7ec')
        text(x(tick),381,f'{tick/1000:g}',14,'middle','mono','#526572')
    text(1128,398,'Time from first write (µs)',14,'end',color='#526572')
    # Mark the clock edges, which precede the gate-level status changes by 1 ns.
    c1,c2=x(write_edges[-1]),x(after[-1])
    for xp in (c1,c2):
        line(xp,94,xp,348,'#82929c',1,'stroke-dasharray="3 4"')
        line(xp,89,xp,102,ink,1.3)
    line(c1,96,c2,96,ink)
    text((c1+c2)/2,90,'7 rising edges',15,'middle')
    def logic(items,y,color):
        pts=[]
        for a,b,v in items:
            assert v in (0,1)
            level=y+(6 if v==0 else -6)
            pts += [(x(a),level),(x(b),level)]
        path('M '+' L '.join(f'{xp:.2f},{yp:.2f}' for xp,yp in pts),color,1.8)
    def bus(items,y,color,fill):
        for i,(a,b,v) in enumerate(items):
            lo,hi=x(a),x(b)
            notch=min((hi-lo)/3,3.3)
            l=notch if i else 0
            r=notch if i<len(items)-1 else 0
            pts=((lo,y),(lo+l,y-10),(hi-r,y-10),(hi,y),(hi-r,y+10),(lo+l,y+10))
            path('M '+' L '.join(f'{xp:.2f},{yp:.2f}' for xp,yp in pts)+' Z',color,1.2,fill)
    logic(clk,ys['CLK'],ink)
    logic(spans('uio_in',lambda v:v&1),ys['WRITE'],blue)
    logic(spans('uio_out',lambda v:(v>>6)&1),ys['READY'],green)
    logic(spans('uio_out',lambda v:v>>7),ys['VALID'],green)
    bus(list(spans('ui_in')),ys['UI[7:0]'],blue,'#edf5fb')
    bus(sel,ys['SELECT'],ink,'#f2f5f7')
    bus(list(spans('uo_out')),ys['UO[7:0]'],green,'#edf7f3')
    for edge,byte,field in zip(write_edges,frame,('A11','A21','B11','B12','A12','A22','B21','B22')):
        text(x(edge),194,f'{byte:02X}',15,'middle','bus',blue)
        text(x(edge),214,field,12.5,'middle','mono','#495c6c')
    text(x(1100),194,f'{val("ui_in",start+1500):02X}',15,'middle','mono','#516775')
    text(x(1100),339,f'{val("uo_out",start+1300):02X}',15,'middle','mono','#516775')
    text(x(1100),305,'0',14,'middle','mono','#516775')
    for (a,b,s),byte,field in zip(selections,out,('C11','C12','C21','C22')):
        mid=x((a+b)/2)
        text(mid,305,s,14,'middle','mono')
        text(mid,339,f'{byte:02X}',16,'middle','bus',green)
        text(mid,358,field,13,'middle','mono','#495c6c')
    src.append('</svg>')
    (folder / (name+'.svg')).write_text('\n'.join(src)+'\n')
    print(name,'writes',bytes(frame).hex(' '),'reads',bytes(out).hex(' '),'latency',len(after))
