import threading
import urllib.request
import time

t0 = time.time()

def f():
    for _ in range(20):
        urllib.request.urlopen("http://backend:8000/api/health").read()

ts = [threading.Thread(target=f) for _ in range(20)]
[x.start() for x in ts]
[x.join() for x in ts]

print("done in", round(time.time() - t0, 1), "s")
