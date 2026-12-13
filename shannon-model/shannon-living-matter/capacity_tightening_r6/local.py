from itertools import permutations, product
st=((100,144,128,88),(145,184,217,128),(130,224,184,144),(58,130,145,100))
hp={3:350,4:350,5:330,6:400,7:420,8:430,9:450,10:460,12:500,14:510,16:530,18:550,20:570,25:610,30:630}
def cost(l):
    x=max(i for i in hp if i<=l)
    return hp[x]+((l**2606//x**2606).bit_length()-1)//25
def fail(w):
    if len(w)>=4 and len(set(w[-4:]))==1:return 'run'
    for i in range(len(w)-8):
        s=0
        for j in range((len(w)-i-3)//2):
            if w[i+j]+w[-1-j]!=3:break
            if j:s+=st[w[i+j-1]][w[i+j]]
            l=len(w)-i-2*j-2
            if j>=2 and s>cost(l)+5*(w[i] in (0,3)):return (i,j+1,l,s)
def safe(w):return all(not fail(w[:i]) for i in range(1,len(w)+1))
