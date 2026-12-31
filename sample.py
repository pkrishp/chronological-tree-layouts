"""CPython 3.11+ and a C++17 compiler. Run with python3 sample.py."""
from pathlib import Path
from random import Random
import subprocess, os
os.chdir(Path(__file__).resolve().parent)
sizes = (8,12,16,20)
groups = (2,3,5)
def senders(r,n,k):
    while True:
        a = [r.randrange(1,k+1) for _ in range(n-1)]
        if len(set(a)) == k:
            return '0'+''.join(map(str,a))
def design():
    for n in sizes:
        tree_rng = Random(20261230+n)
        rng = {k:Random(100000+n*100+k) for k in groups}
        for t in range(1,5001):
            p = '-'+''.join(chr(65+tree_rng.randrange(j)) for j in range(1,n))
            yield n,t,p,*(senders(rng[k],n,k) for k in groups)
if __name__=='__main__':
    subprocess.run(['g++','-O3','-std=c++17','orders.cpp','-o','orders'],check=True)
    inputs=''.join(' '.join(map(str,l))+'\n' for l in design())
    with open('frontiers.csv','w') as f:
        f.write('n,trial,parents,senders,orders,frontier\n'); f.flush()
        subprocess.run(['./orders'],input=inputs,text=True,stdout=f,check=True)
    Path('orders').unlink()
