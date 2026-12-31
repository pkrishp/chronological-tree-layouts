// Enumerate sibling permutations in row order. The last message sits on the active path.
#include <algorithm>
#include <array>
#include <cassert>
#include <iostream>
#include <vector>
#include <string>
using namespace std;
constexpr int N=20, K=3, M=N*N+1;
int n, previousRow[K][N], fixedChild[N], positionOf[N], child[N][N], nc[N];
int best[K][M], lowest, highest;
long long visits;
struct Occupancy { int slot[N]; int end; };
void visit(int i, Occupancy s, int width, array<int,K> dist){
    if(i==n){
        ++visits;
        lowest=min(lowest,width); highest=max(highest,width);
        for(int a=0;a<K;++a) best[a][width]=min(best[a][width],dist[a]);
        return;
    }
    int x=0; while(s.slot[x]!=i) ++x;
    positionOf[i]=x;
    for(int a=0;a<K;++a){
        int j=previousRow[a][i];
        if(j>=0)dist[a]+=abs(x-positionOf[j]);
    }
    if(!nc[i]){
        width+=s.end; s.slot[x]=-1;
        while(s.end && s.slot[s.end-1]==-1)--s.end;
        visit(i+1,s,width,dist);
    }else{
        // The inherited lane and the locations of available lanes do not depend on the permutation.
        int lanes[N]; lanes[0]=x;
        for(int j=1,h=0;j<nc[i];j++){
            while(h<s.end && s.slot[h]!=-1)++h;
            if(h==s.end) ++s.end;
            lanes[j]=h++;
        }
        do {
            for(int j=0;j<nc[i];++j)s.slot[lanes[j]]=child[i][j];
            visit(i+1,s,width+s.end,dist);
        }while(next_permutation(child[i]+(fixedChild[i]>=0),child[i]+nc[i]));
    }
}
int main(){
    int tid; string parents,labels[K];
    while(cin>>n>>tid>>parents>>labels[0]>>labels[1]>>labels[2]){
        assert(n<=N && parents.size()==size_t(n));
        fill(nc,nc+n,0);fill(fixedChild,fixedChild+n,-1);
        for(int i=n-1;i;i=parents[i]-'A')fixedChild[parents[i]-'A']=i;
        long long expected=1;
        for(int i=0;i<n;i++){
            if(fixedChild[i]>=0)child[i][nc[i]++]=fixedChild[i];
            for(int j=i+1;j<n;++j)if(parents[j]-'A'==i && fixedChild[i]!=j){
                child[i][nc[i]++]=j;expected*=nc[i]-(fixedChild[i]>=0);
            }
        }
        for(int a=0;a<K;++a){
            int last[10];fill(last,last+10,-1);
            for(int j=0;j<n;++j){
                int z=labels[a][j]-'0';previousRow[a][j]=last[z];last[z]=j;
            }
            fill(best[a],best[a]+M,M);
        }
        visits=0;lowest=M;highest=-1;
        Occupancy root{};root.end=1;
        visit(0,root,0,{0,0,0});
        assert(visits==expected);
        for(int a=0;a<K;++a){
            cout<<n<<','<<tid<<','<<parents<<','<<labels[a]<<','<<visits<<',';
            int record=M;
            for(int w=lowest;w<=highest;++w)if(best[a][w]<record){
                if(w!=lowest)cout<<' ';
                cout<<w<<':'<<best[a][w];record=best[a][w];
            }
            cout<<'\n';
        }
    }
}
