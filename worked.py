from verify import layouts,distances
from summarize import pick,weights
for p,labels in [('-AAAACEC','01231312'),('-AAAACEC','01231132'),('-ABCDDDA','01321312')]:
    points=set()
    print('Parents',p,'Senders',labels)
    for o,x,w in layouts(p):
        ds=distances(x,labels)
        points.add((sum(w),sum(ds)))
        print(o[0] if p=='-AAAACEC' else o[3],x,w,ds,sum(w),sum(ds))
    efficient=[]
    for w,d in sorted(points):
        if not efficient or d<efficient[-1][1]:efficient.append((w,d))
    print('Efficient pairs',efficient)
    print([(l,pick(efficient,l)) for l in weights])
