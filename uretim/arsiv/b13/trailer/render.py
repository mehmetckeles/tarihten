import sys, base64, subprocess, http.server, threading, functools, os
from playwright.sync_api import sync_playwright
D = os.path.dirname(os.path.abspath(__file__))
mode = sys.argv[1]  # "still" t1,t2,... or "video"
srv = http.server.ThreadingHTTPServer(('127.0.0.1', 8771), functools.partial(http.server.SimpleHTTPRequestHandler, directory=D))
threading.Thread(target=srv.serve_forever, daemon=True).start()
with sync_playwright() as p:
    b = p.chromium.launch()
    pg = b.new_page(viewport={'width': 1080, 'height': 1920})
    pg.goto('http://127.0.0.1:8771/sahne.html'); pg.evaluate('window.ready')
    if mode == 'still':
        for t in sys.argv[2].split(','):
            u = pg.evaluate(f'draw({t})')
            open(f'{D}/still_{t}.jpg', 'wb').write(base64.b64decode(u.split(',')[1]))
    else:
        fps = 30; dur = float(sys.argv[2]); n = int(dur * fps)
        ff = subprocess.Popen(['ffmpeg', '-y', '-v', 'error', '-f', 'image2pipe', '-framerate', str(fps), '-c:v', 'mjpeg', '-i', '-',
                               '-i', f'{D}/ses.wav', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '20', '-pix_fmt', 'yuv420p',
                               '-c:a', 'aac', '-b:a', '192k', '-shortest', '-movflags', '+faststart', f'{D}/fragman-13.mp4'], stdin=subprocess.PIPE)
        for i in range(n):
            u = pg.evaluate(f'draw({i/fps})')
            ff.stdin.write(base64.b64decode(u.split(',')[1]))
        ff.stdin.close(); ff.wait()
    b.close()
srv.shutdown()
