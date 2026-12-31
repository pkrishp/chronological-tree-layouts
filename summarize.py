"""Rebuild all aggregate results using only the standard library."""
from collections import defaultdict
import csv, os, statistics as st
from pathlib import Path
os.chdir(Path(__file__).resolve().parent)
def frontier(s):
    return [tuple(map(int,x.split(':'))) for x in s.split()]
def load():
    groups=defaultdict(list)
    with open('frontiers.csv') as f:
        for r in csv.DictReader(f):
            a=frontier(r['frontier'])
            k=len(set(r['senders']))-1
            assert len(r['parents'])==len(r['senders'])==int(r['n'])
            assert all(u<w and v>d for (u,v),(w,d) in zip(a,a[1:]))
            groups[int(r['n']),k].append((a,int(r['orders'])))
    return groups
weights=[0,0.5,1,2,4,'D']
def pick(a,l):
    if l=='D': return a[-1]
    return min(a,key=lambda z:(z[0]+l*z[1],z[0],z[1]))
def summary(groups):
    def stats(key,s):
        a=[f for f,_ in s]
        b=[f for f in a if len(f)>1]
        cost=[f[-1][0]-f[0][0] for f in b]
        gain=[f[0][1]-f[-1][1] for f in b]
        return [*key,len(a),sum(o for f,o in s),len(b),100*len(b)/len(a),st.mean(cost),st.median(cost),st.mean(gain),st.median(gain),max(cost),max(gain),sum(i==1 for i in cost),sum(len(f)>2 for f in a),st.mean(f[0][0] for f in a),st.mean(f[0][1] for f in a)]
    allcases=sum(groups.values(),[])
    with open('summary.csv','w') as f,open('weights.csv','w') as g:
        w=csv.writer(f);w.writerow('n agents cases orders conflicts percent mean_cost median_cost mean_gain median_gain maximum_cost maximum_gain cost_one three_or_more mean_W0 mean_D0'.split())
        v=csv.writer(g);v.writerow('n agents weight cases mean_W mean_D mean_extra_W mean_saved_D changed'.split())
        for key,s in [*groups.items(),*(( (n,'all'),sum([t for (m,k),t in groups.items() if m==n],[])) for n in sorted({n for n,k in groups})),(('all','all'),allcases)]:
            w.writerow(stats(key,s))
            for l in weights:
                z=[(*pick(a,l),*a[0]) for a,_ in s]
                v.writerow([*key,l,len(z),st.mean(w for w,d,i,j in z),st.mean(d for w,d,i,j in z),st.mean(w-i for w,d,i,j in z),st.mean(j-d for w,d,i,j in z),sum(w!=i for w,d,i,j in z)])
if __name__=='__main__':summary(load())
