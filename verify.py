"""Independent enumeration with direct column assignments and row-by-row checks."""
from itertools import permutations, product
from summarize import frontier
from csv import DictReader
def layouts(p):
    n=len(p)
    par=[-1]+[ord(v)-65 for v in p[1:]]
    active={}; i=n-1
    while i:
        active[par[i]]=i;i=par[i]
    kids=[[j for j,k in enumerate(par) if k==i] for i in range(n)]
    choices=[]
    for i,k in enumerate(kids):
        fixed=(active[i],) if i in active else ()
        choices.append([fixed+r for r in permutations(j for j in k if j not in fixed)])
    counts=[1]
    for k in kids:counts.append(counts[-1]-1+len(k))
    lower=sum(max(a,b) for a,b in zip(counts,counts[1:]))
    assert lower==sum(i-parent for i,parent in enumerate(par) if i)+kids.count([])
    for orders in product(*choices):
        x=[0]*n;x[0]=1; widths=[]
        for i,children in enumerate(orders):
            used={z for z in x[i:] if z}
            assert len(used)==counts[i] and x[i]
            if children:
                x[children[0]]=x[i]
                for j in children[1:]:
                    x[j]=next(t for t in range(1,n+1) if t not in used)
                    used.add(x[j])
            widths.append(max(used))
        assert max(widths)==max(counts) and sum(widths)>=lower
        yield [''.join(chr(65+v) for v in k) for k in orders],x,widths
def distances(x,s):
    return [sum(abs(i-j) for i,j in zip(a,a[1:])) for l in sorted(set(s))
            for a in [[v for v,z in zip(x,s) if z==l]]]
def check():
    ncases=orders=0
    with open('frontiers.csv') as f:
        rows=DictReader(f)
        for r in rows:
            group=r,next(rows),next(rows)
            if int(r['n'])>12 and int(r['trial'])>100:continue
            points=[{} for t in group];m=0
            for o,x,w in layouts(r['parents']):
                m+=1
                for t,b in zip(group,points):
                    d=sum(distances(x,t['senders']))
                    b[sum(w)]=min(d,b.get(sum(w),10000))
            for t,b in zip(group,points):
                assert m==int(t['orders'])
                actual=[]
                for a,d in sorted(b.items()):
                    if not actual or d<actual[-1][1]:actual.append((a,d))
                assert actual==frontier(t['frontier'])
            orders+=m*3;ncases+=3
    print(ncases,orders)
if __name__=='__main__':check()
