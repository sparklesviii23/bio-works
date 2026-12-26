#!/usr/bin/env python3
"""Round 14 integer and finite checks. Sole author: Pomirleanu Vlad-Andrei."""
import argparse
import hashlib
import itertools
import json
import math
import os
import subprocess
import sys
import tempfile
from fractions import Fraction as Q
from functools import lru_cache
from pathlib import Path

HERE = Path(__file__).resolve().parent
LOCK = "1bcb5bdc687735a771ada5ab963d1f5092e819174644ca557f7ae4eed633f789"
DATA = "5173ae312badb91502b2f5961c37e0e6ad51cf5a77156209379fe47c6b00feaf"
R9GRAPH = "de39616250224e0043009fc1001629fe03b7770c0e0ec0724399d631297636b8"
AUTH = "Pomirleanu Vlad-Andrei"


class Failure(Exception):
    pass


def require(ok, label):
    if not ok:
        raise Failure(label)


def fetch(path, expected):
    a = path.read_bytes()
    require(hashlib.sha256(a).hexdigest() == expected, "invalid SHA-256 for " + path.name)
    return a


def model_checks(ref, data):
    global C, A, M, table, at, tr, wt
    C = json.loads(data)
    A = C["alphabet"]
    require(A == "ACGT" and C["sole_author"] == AUTH and C["threshold"] == 0, "metadata")
    M = C["stack_magnitudes"]
    table = dict(C["loops"])
    at = C["at_end"]
    tr = str.maketrans(A, A[::-1])
    wt = {a+b: M[i][j] for i, a in enumerate(A) for j, b in enumerate(A)}
    text = " ".join(ref.decode("utf-8").split())
    require(all(("| "+a+", "+b+" => -"+str(wt[a+b])) in text
                for a in A for b in A), "stack entries")
    require("["+", ".join("(%d, %d)" % p for p in table.items())+"]" in text,
            "loop table")
    require("def terminalAT : Int := 5" in text and at == 5, "terminal AT")
    require(C["power"] == 2606 and C["divisor"] == 25 and
            "Nat.log2 (n ^ 2606 / x ^ 2606) / 25" in text, "integer interpolation")
    require(all(wt[p] == wt[rc(p)] for p in wt), "opposite stacks")
    require(min(wt.values()) == 58 and max(wt.values()) == 224, "stack extrema")
    require(all(hp(n) == y for n,y in table.items()), "exact table return")
    require([(n,m) for n in range(3,30) for m in range(n+2,32)
                if hp(n)>hp(m)] == [(3,5)], "gap increase by at least two")
    require(hp(5) < hp(4) and hp(14) < hp(13) and hp(30) < hp(29),
            "exceptions to one-step monotonicity")
    require(min(hp(n) for n in range(3,31)) == 330, "minimum loop cost")
    require(hp(1000) >= 5*224, "short-pair radius")
    print("ok  locked Lean bytes, pinned inputs, stack and loop checks")


@lru_cache(None)
def hp(n):
    require(n >= 3, "gap domain")
    x = max(s for s in table if s <= n)
    v = pow(n,2606)//pow(x,2606)
    return table[x] + (v.bit_length()-1)//25


def rc(s):
    return s[::-1].translate(tr)


def score(s):
    return sum(wt[s[i:i+2]] for i in range(len(s)-1)) - at*(s[0] in "AT")


def cg(s):
    return s.count("C")+s.count("G")


def neg(s, i, j, k):
    gap = j+1-i-2*k
    if gap < 3 or k < 1:
        return False
    x = s[i:i+k]
    return "?" not in x and x == rc(s[j+1-k:j+1]) and score(x) > hp(gap)


def runs(s):
    return not any(b*4 in s for b in A)


def gq(s):
    g = [0]*len(s)
    for i in range(len(s)-2):
        if s[i:i+3] != "GGG":
            continue
        g[i] = 1+max([0]+[g[i-d] for d in range(4,11) if i >= d])
        if g[i] >= 4:
            return False
    return True


def legal(s):
    # Test every pair of arm starts and length. Lengths 1,2 cost at most 224.
    return runs(s) and gq(s) and not any(
        neg(s,i,j,k) for k in range(3,(len(s)-3)//2+1)
        for i in range(len(s)-2*k-2) for j in range(i+2*k+2,len(s)))


def rational_checks():
    n = Q(C["round9_growth_input"])
    b, r, a = map(Q,(C["exponential_majorant"],C["loop_envelope"],C["column_multiplier"]))
    v = C["column"]
    require(b**2606 > 2**25, "strict radius envelope")
    require(all(sum(b**(2*M[i][j])*v[j] for j in range(4)) <= a*v[i]
                for i in range(4)), "weighted moment supervector")
    require(3*31**2*sum(v) < 9**3*min(v)*a, 'one-sided list constant')
    require(a < r**3 and n > r > 2, "growth versus cube root")
    eta, xi, z, t = [Q(C["cutoffs"][k]) for k in ("eta","xi","z","ceiling")]
    require((eta,xi,z,t)==(Q(1,10000),Q(1,1000),Q(1,1000),Q(332,100)), "cutoffs")
    # Raise the robust list inequality to 30000 and clear denominators.
    # Integer products avoid a repeated large-integer gcd.
    def smaller(factors):
        lhs = 1
        rhs = 1
        for frac, power in factors:
            if power < 0:
                frac, power = 1/Q(frac), -power
            lhs *= pow(frac.numerator,power)
            rhs *= pow(frac.denominator,power)
        return lhs < rhs
    require(smaller([(r,30003),(b,896),(1+z,60006),(z,-12),
                     (Q(4),6),(t,-29997)]), "edit-ball base")
    require(smaller([(r,3000),(b,1792),(t,-3000)]) and t<n, "orientation base")
    require(2*sum(4**(d-4)*r**(-d) for d in range(4,12)) < 1, "four-letter chain")
    require(10**2606 > (2**25)**7, "reversal loss at tenfold gap")
    require(25*289 > 2*2606 and
            30**2606 * 2**(25*(18*224+1)) < 2**(59*2606),
            "alternation scale and padding constant")
    require(all(sum(wt[(s*2)[i:i+2]] for i in range(2))==289
                for s in ("AC","CA","GT","TG")), "two-step edge sums")
    require(max(table.values())<=630 and 58*(24//2-3)-5>350,
            "large overlapping arm clip")
    for edge, num, den in ((289,1,4),(258,2,5)):
        require(n**(den*2*2606) > 2**((den+num)*25*edge),
                "alternating excess-growth exponent")
    require(b**224 < 8 and Q(101,100)**256>4 and
            r*Q(101,100)<Q(337,100)<n, "inaccessible endpoint rate")
    require(8*256==2048 and 2*8==16, "span to completion conversion")
    print("ok  exact moment, edit, orientation, return and predecessor inequalities")


def periodic_check(U, V, middle):
    # Every seven-window is pure periodic on one side or is near the splice.
    segment = U*4+middle+V*4
    require(runs(segment) and "GGG" not in segment, "local periodic conditions")
    words = {segment[i:i+7] for i in range(len(segment)-6) if "?" not in segment[i:i+7]}
    require(all(rc(u) not in words for u in words), "opposite seven-windows")
    # All shorter negative pairs have span < 1012 by the loop check.
    # An occurrence wholly in a tail translates by the period to near the middle.
    s = U*90+middle+V*90
    for k in range(3,7):
        ends = {}
        for j in range(len(s)-k+1):
            u = s[j:j+k]
            if j >= k+3:
                v = s[j-3-k:j-3]
                if "?" not in v:
                    ends.setdefault(v,[]).append(j-3)
            if "?" not in u:
                v = rc(u)
                if v not in ends:
                    continue
                z = score(v)
                # Positions are half-open ends of left arms.
                for e in reversed(ends[v]):
                    if j-e >= 1000:
                        break
                    require(z <= hp(j-e), "negative periodic splice")
    return len(words)


def examples():
    E = C["periodic_hole"]
    U,V = E["left"], E["right"]
    require(len(U)==len(V)==12 and cg(U)==6 and cg(V)==7, "periods")
    sizes = [periodic_check(U,V,c) for c in ("?", E["bridge"])]
    for c, (i,j,k,h,l) in E["arms"].items():
        s = U+c+V
        require(neg(s,i,j,k) and score(s[i:i+k])==h and hp(j+1-i-2*k)==l,
                "failure at hole " + c)
    require(set(E["arms"]) == set("ACT") and not runs(U+"G"+V), "all four alternatives")
    print("ok  periodic one-hole obstruction and bridge, seven-window counts",sizes)
    dead = "".join(A[int(i)] for i in C["dead_end_12"])
    require(len(dead)==37 and cg(dead)==18 and legal(dead) and
            all(not legal(dead+c) for c in A), "dead end")
    for key in ("falling_stack","rising_stack"):
        x,y = C[key]
        require(legal(x) and not legal(y) and neg(y,0,8,3) and x[1:]==y[1:],
                "one-site example " + key)
        require((key=="falling_stack") == (score(x[:3])>score(y[:3])),
                "direction of mutation")
    eq, pen = C["equality"], C["terminal"]
    require(legal(eq) and eq[:4]==rc(eq[-4:]) and score(eq[:4])==hp(len(eq)-8)==500,
            "strict equality passes")
    require(legal(pen) and pen[:4]==rc(pen[-4:]) and
            score(pen[:4])<hp(len(pen)-8)<score(pen[:4])+5, "terminal correction matters")
    print("ok  length-37 dead end, both flip counterexamples, equality and terminal cases")


def marker_checks():
    p = "CCCA"*30
    W = C["marker"]
    require(W==p[1:18] and W==W[::-1] and len(W)==17 and
            gq(rc(W)) and 58*(10-3)-5>max(hp(n) for n in (4,5,6)), "alternating marker")
    require(all(not gq(rc(p[i:i+18])) for i in range(4)), "blocking period")
    for k in range(1,18):
        for i in range(4):
            w = p[i:i+k]
            require(not gq(rc(w)) or w in W, "all live fragments represented")
            if 3<=k<10:
                for start_gap in (0,1,2,3):
                    require(any(W[h:h+k]==w and start_gap+h>=3
                                for h in range(7)), "alignment and margin")
    require(len(set(p[i:i+3] for i in range(4)))==4, "phase identification")
    t = p.replace("A", "T")
    V = W.replace("A","T")
    require(W==W[::-1] and V==V[::-1] and rc(W)=="GGTGGGTGGGTGGGTGG",
            "dual joins words")
    require(all((not gq(rc(t[i:i+18]))) for i in range(4)), "second buffer")
    require(all(not gq(rc(t[i:i+k])) or t[i:i+k] in V
                for k in range(1,18) for i in range(4)), "second live fragments")
    require(len(set(t[i:i+3] for i in range(4)))==4, "second phases")
    require(all(any(V[h:h+k]==t[i:i+k] and h>=3 for h in range(7))
                for i in range(4) for k in range(3,10)), "second short alignment")
    require(legal(V+rc(W)+"TG"*8) and legal("GT"*8+rc(W)+V)
            and legal(W+"A"+V) and legal(V+"A"+W), "two joins")
    require(17-(V.rfind("CCC")+3)+rc(W).find("GGG")==6 and
            score("CCC")==368 and min(hp(d) for d in range(6,31))>=400, "triple gap")
    for j in range(18):
        a = "CA"*18+W[:j]
        require(runs(a) and runs(rc(a)) and gq(a) and gq(rc(a)),
                "alternating prefix induction")
    require(legal(W+rc(V)+"AG"*8) and legal("GA"*8+rc(V)+W),
            "second pair of joins")
    for j in range(18):
        a = "CT"*18+V[:j]
        require(runs(a) and runs(rc(a)) and gq(a) and gq(rc(a)),
                "second alternating prefix induction")
    require(25*258>2*2606, "second exponential scale")
    for u in ("AG","GA","CT","TC"):
        a = u*10
        require(score(a[:3])<=330 and 350<score(a[:4])<400 and
                sum(wt[a[i:i+2]] for i in range(2))==258 and
                min(wt[a[i:i+2]] for i in range(2))==128, "alternating edges II")
    for m in (5,6,7):
        a = "AGAG"+"CTCTCTCT"[:m]
        require(legal(a) and neg("AGAGCTCTCTCT",0,11,4), "second exception")
    # Verify both strand orders used by the alternating-run argument.
    for u in ("AC","CA","GT","TG"):
        a = u*10
        require(score(a[:3])<=330 and 420<score(a[:4])<=430+5 and
                score(a[:4])<=hp(9), "short alternating scores")
        require(all(wt[a[i:i+2]] >=144 for i in range(2)), "alternating edges")
        require(all(w[0]==w[1] or w[1]==w[2] or w[2]==w[3]
                    for w in [W[i:i+4] for i in range(14)]), "transition at W")
    # The short exception has no m-word of the other alternating alphabet.
    for m,s in enumerate(C["short_obstructions"],5):
        require(legal(s) and len(s)==m+4 and "GTGTG" not in s and
                neg(s+("ACACACAC"[m:]),0,11,4), "short gap near exception")
    # Small disjoint local samples straddling a splice, not an exhaustive
    # replacement theorem. Full correctness is supplied by the proof.
    tested = 0
    for a,b in itertools.product([x+y for x in A for y in A], repeat=2):
        if legal(a+W+b):
            require(legal(a+p[1:22]+b), "one-block expansion")
            tested += 1
    print("ok  periodic marker, short gap exceptions,",tested,"legal expansion checks")


def independent_enumeration():
    # A second finite reader uses sums of digit indices for paired positions.
    # At n<=9 the only possible negative pair is (0,8,3), with gap exactly three.
    # At these lengths the quadruplex is impossible.
    hist = []
    for n in range(10):
        count = checked = filtered = 0
        for digits in itertools.product(range(4), repeat=n):
            word = "".join(A[z] for z in digits)
            ok = True
            for i in range(3,n):
                if digits[i]==digits[i-1]==digits[i-2]==digits[i-3]:
                    ok = False
                    break
            if ok and n==9 and all(digits[i]+digits[8-i]==3 for i in range(3)):
                value = M[digits[0]][digits[1]]+M[digits[1]][digits[2]]
                ok = value <= 350 + 5*(digits[0] in (0,3))
            require(ok==legal(word), "independent small reader at n="+str(n))
            g = sum(x in (1,2) for x in digits)
            require(g==cg(word), "independent counts")
            count += ok
            filtered += ok and 2*n<=5*g<=3*n
            checked += 1
        require(checked==4**n, "exhaustion")
        hist.append((count,filtered))
    require(hist[-1]==(242078,124662), 'small histogram')
    print("ok  enumeration of all lengths 0 to 9, last counts", hist[-1])
    for u,v,w in itertools.product(range(4,11), repeat=3):
        triple = lambda t: "GGG"+"A"*(t-3)
        example = triple(u)+triple(v)+triple(w)+"GGG"
        require(not gq(example) and gq(example[:-1]), "quadruplex spacings")
    for d in range(2,35):
        for s in range(d*d):
            a=s%d
            b=s-a
            require(0<=a<d and b%d==0 and 0<=b<d*d and a+b==s, "sum cover")
    print("ok  343 quadruplex gap triples and sample sum covers")


def conflict_check():
    # N is only the length in the inequality. The event graph itself is not built.
    import bisect
    from collections import Counter, defaultdict
    shape = defaultdict(Counter)
    longcost = [hp(i) for i in range(30,1001)]
    require(longcost==sorted(longcost) and longcost[-1]>5*224, "loop cutoff")
    for k in range(3,7):
        for letters in itertools.product(A,repeat=k):
            u = "".join(letters)
            if not runs(u):
                continue
            t, outer, inner = score(u),score(u[1:]),score(u[:-1])
            gaps = [l for l in range(3,30)
                    if outer<=hp(l)<t and inner<=hp(l+2)]
            first = max(bisect.bisect_left(longcost,outer),
                        bisect.bisect_left(longcost,inner)-2)
            stop = bisect.bisect_left(longcost,t)
            gaps.extend(range(30+first,30+stop))
            for gap in gaps:
                counts = shape[k,k+gap]
                counts["total"] += 1
                counts.update(enumerate(u))
    require([sum(c["total"] for (k,_),c in shape.items() if k==j)
             for j in range(3,7)]==[52,1347,14982,158718], "retained shape counts")
    require(len(shape)==907 and max(k+d for k,d in shape)==722, "finite support")
    rows = []
    for (k,d), counts in shape.items():
        w = counts["total"]*16**(6-k)
        f = max(v for h,v in counts.items() if h!="total")*16**(6-k)
        rows.append((k,d,w,f))
    for k,d in ((3,6),(3,7),(4,9),(5,30),(6,400)):
        for j,e in ((3,6),(4,9),(5,7+5),(6,470)):
            aa=[x+t for x in (0,d) for t in range(k)]
            bb=[x+t for x in (0,e) for t in range(j)]
            s = k+j-1
            require(len({x-y for x in aa for y in bb})==
                    s+2*min(s,d,e)+min(s,abs(d-e)), "difference set")
    W = sum(x[2] for x in rows)
    mass = 0
    for i,(k,d,u,f) in enumerate(rows):
        for h in range(i+1):
            j,e,v,g = rows[h]
            s = k+j-1
            overlap = s+2*min(s,d,e)+min(s,abs(d-e))
            mass += (1+(h!=i))*overlap*(u*v-min(u*g,v*f))
    require(W==956254 and mass==16968684316462 and
            96000*mass>100000*(16**6)*W, "Rayleigh obstruction")
    print("ok  907 shapes, asymmetric activity obstruction",W,mass)



def periodic_flux_checks():
    # Literal search over cyclic words, both orientations and finite gap representatives.
    for ex in C["balance_examples"]:
        w = ex["word"]
        n = len(w)
        require(5*cg(w)<2*n or 5*cg(w)>3*n, "composition outside the band")
        ext = w*(7+100//n)
        require(gq(ext) and runs(ext), "periodic local tests")
        windows = {}
        for k in range(3,2*n):
            byword = {}
            for i in range(n):
                byword.setdefault(ext[i:i+k],[]).append(i)
            windows[k] = byword
        require(not any(rc(x) in windows[n] for x in windows[n]),
                "no opposing full periods")
        for k in range(3,n):
            for i in range(n):
                for ell in range(3,30+n):
                    require(not neg(ext,i,i+2*k+ell-1,k), "original periodic arm")
        gap = [min(hp(l) for l in range(3,30+n) if l%n == i) for i in range(n)]
        def feasible(pos,b):
            s = ext[:pos]+b+ext[pos+1:]
            if not (runs(s) and gq(s)):
                return False
            for k,byword in windows.items():
                for i in range(pos+1-k,pos+1):
                    x = s[i:i+k]
                    y = rc(x)
                    for j in byword.get(y,()):
                        if score(x)>gap[(j-i-k)%n] or score(y)>gap[(i-j-k)%n]:
                            return False
            return True
        tab = [[0,0,0] for _ in range(4)]
        for i,b in enumerate(w):
            alternatives = "".join(c for c in A if feasible(i+(3+40//n)*n,c))
            require(b in alternatives,"original symbol available")
            row = tab[len(alternatives)-1]
            row[0] += 1
            row[1] += (b in "GC")
            row[2] += cg(alternatives)
        require(tab==ex["counts"] and all(z==j*y for j,(_,y,z) in enumerate(tab,1)),
                "both conditional balance equations by cardinality")
        print("ok  periodic exchange test",str(cg(w))+"/"+str(n),tab)



def gluing_check():
    # An arm with k alternating letters has flat two-step increments of 289.
    for a in ("AC","CA","GT","TG"):
        s = a*50
        for k in range(1,98):
            v = score(s[:k])
            require(score(s[:k+2])==v+289 and
                    289*k-301 <= 2*v <= 289*k+2,"alternating score envelope")
    for x in range(1,25):
        # Phase-dependent, small unmodified gluing checks.
        u = "".join("AC"[j%2] for j in reversed(range(x)))
        v = rc(u)
        gap = "CCCA"*(x//4+1)
        w = u+gap+v
        require(runs(w) and gq(w) and cg(u+v)==2*(x//2), "unchanged alphabet join")
    # Integer powers only. n = 2^q. The construction is tested on full strings.
    for q in (16,17,18,19):
        n = 1<<q
        D = (n+q*q-1)//(q*q)
        t = 2*((hp(D)-1)//289)
        require(t>=4 and 289*t+2<=2*hp(D)<289*(t+2)+2,"spacing")
        s = 2+4*((D-2+3)//4)
        buf = list("AC"*(n//2))
        flips = list(range(2,s+1,4))+list(range(s+t,n,t))
        for i in flips:
            require(buf[i]=="A","C substitution target")
            buf[i]="C"
        left = "".join(buf)[::-1]
        # Verify the longest alternating suffix at each possible end.
        require(runs(left) and "G" not in left and cg(left)==n//2+len(flips),"breaks")
        length=0
        for i,c in enumerate(left):
            length=length+1 if i and left[i-1]!=c else 1
            if length>=4:
                require(length<t and n-1-i>=D,"alternating lengths across the join")
        require(5*(n+len(flips))<=6*n,"whole-word upper GC")
    require(Q(25*289,2*2606)>1,"exponential gluing")
    print("ok  alternating gluing, finite spacing constructions through 2^19")



def moments_checks():
    # The large words are not allocated. Test the distance formula, both arm
    # phases, and all finite turns in the renewal construction separately.
    require(9**2606 < 4**2606*2**(25*139) and 25*289>2606,
            "distance comparison and geometric increase")
    require(30**2606*2**(25*(289*9-630)) > (100*20)**2606, "initial distance")
    for k in (20,22,32,40):
        a = 289*(k-2)//2
        q = 30**2606 * 2**(25*(a-630))
        lo,hi = 0,1
        while (4*hi)**2606 < q:
            hi *= 2
        while hi-lo>1:
            mid = (lo+hi)//2
            if (4*mid)**2606 < q:
                lo = mid
            else:
                hi = mid
        d = 4*hi
        reps = d//(8*k)
        n = reps*k
        require(d<=10*n and 8*n<=d and reps>=2 and
                a<=hp(d)<=hp(2*d)<a+139 and 2*n+d+1<2*d, "burst spacing")
        r = "CC"+"AC"*(k//2-1)
        w = (r+"A")[-k:]
        require(rc(w)=="TG"*(k//2) and score(rc(w))>=a+139 and
                max(score(rc(w)[:-1]),score(rc(w)[1:]))<=a, "ending arm")
        require((n-k)//2>=n//3, "many starts")
        j = "A"+"CCCA"*12
        for z in itertools.product(["AAAC","AACC"],repeat=3):
            block = j+"CC"+"".join(z)+"C"+j
            require(runs(block) and "ACAC" not in block and "CACA" not in block,
                    "guard and data joins")
        block = j+r*4+"C"+j
        require(runs(block) and "AC"*(k//2) not in block and
                "CA"*(k//2) not in block and j[:3]=="ACC" and j[-3:]=="CCA",
                "defect and alternating edges")
    w = C["marker"]
    g = ("CCCA"*8)[1:22]
    require(all(legal(g+u+g) for u in ("A","AA","AAAC"*2)), "consecutive increases")
    require(all(legal(x) for x in (g+"AAAC"*5+g, g+"AAAC"*4+w)),
            "low composition family")
    print("ok  guarded renewal, infinitely many witness scales, short marker insertions")


def asymmetric_scans():
    # Exhaust threshold words in both directions. Deleting the offset on the
    # other strand gives exactly the same ordered label.
    target = 505
    observed = 0
    for digits in itertools.product(A,repeat=7):
        w = "".join(digits)
        edges = [wt[w[i:i+2]] for i in range(len(w)-1)]
        for offset in range(3):
            if sum(edges) < target+224*offset:
                continue
            j = offset+1
            while sum(edges[offset:j-1]) < target:
                j += 1
            a = w[offset:j]
            other = rc(w)
            last = len(w)-offset
            b = last-1
            weight = 0
            while weight < target:
                b -= 1
                require(b>=0, "backward threshold search")
                weight += wt[other[b:b+2]]
            require(a==rc(other[b:last]), "opposed threshold scan")
            observed+=1
    require(observed>4**7, "scan test size")
    # Positive labels have probability 1/L. Test tiny exact subcubes,
    # including constraints shared by several candidates.
    L = 3
    families = [({0,1},{2,3,4,5}),({0,3},{2,4}),({4,5},{0,1,2,3}),
                (set(),{0,2,5}),({2},{0,1,3,4,5})]
    total = Q()
    for assignment in itertools.product((0,1), repeat=6):
        positives = {i for i,x in enumerate(assignment) if x}
        retained = [(p,n) for p,n in families if p<=positives and not n & positives]
        require(all(not p & q for p,n in retained for r,q in retained),
                "compatible selected labels")
        total += len(retained)*Q(1,L)**len(positives)*Q(L-1,L)**(6-len(positives))
    require(total==sum(Q(1,L)**len(p)*Q(L-1,L)**len(n) for p,n in families),
            "exact label average")
    w = C["marker"]
    g = ("CCCA"*10)[1:22]
    tails = ("A","AA","AAA","AACA")
    require({len(u)%4 for u in tails}==set(range(4)) and
            all(legal(g+u+w) for u in tails), "all terminal residues")
    for x in A:
        for i in "AT":
            for j in "CG":
                require(wt[x+i]<wt[x+j] and wt[i+x]<wt[j+x], "exchange monotonicity")
    require(Q(43700,10000)**5 < Q(339320,100000)**5*Q(155,100)**3
            and Q(29913,10000)**5 < Q(339320,100000)**5*Q(73,100)**2,
            "earlier restricted tails")
    print("ok  asymmetric threshold scans",observed,", biased labels and terminal lengths")


def circular_scans():
    # Finite check of the cut and alignment identities. Small circles are
    # allowed to be illegal. No asymptotic inference uses their frequencies.
    n,L,T = 6,4,125
    total=hits=wrap=mixed=0
    for digits in itertools.product(A,repeat=n):
        w = "".join(digits)
        x = w*3
        plus,minus=set(),set()
        for i in range(0,n,L):
            j=i+1
            while score(x[i:j])+5*(x[i] in "AT")<T:
                j+=1
            plus.add(x[i:j])
        for e in range(n,2*n):
            j=e-1
            while score(x[j:e])+5*(x[j] in "AT")<T:
                j-=1
            minus.add(rc(x[j:e]))
        if plus & minus:
            mixed+=1
        require(len(plus)<=(n+L-1)//L and len(minus)<=n, "cyclic scan count")
        for i in range(n):
            skip=next(d for d in range(L) if (i+d)%n%L==0)
            for k in range(2,n+1):
                u=x[i:i+k]
                if sum(wt[u[j:j+2]] for j in range(k-1)) < T+224*skip:
                    continue
                total+=1
                wrap+=int(i+k>n)
                v=u[skip:]
                z=1
                while sum(wt[v[j:j+2]] for j in range(z-1))<T:
                    z+=1
                require(v[:z] in plus, "cyclic shortest prefix")
                if rc(u) in w+w[:-1]:
                    hits+=1
                    require(v[:z] in minus, "closed circular label")
    require(min(wrap,hits,mixed)>0, "nonvacuous cyclic cases")
    # Positive only, both, negative only. Verify a joint trit average.
    sets=[({0,1},{1,2}),({1},{0,1,2}),({0,2},{2}),({2},{1})]
    prob=(Q(1,L),Q(1,L),Q(L-2,L))
    for p,m in sets:
        mass=Q()
        for a,b,c in itertools.product(range(3),repeat=3):
            t=(a,b,c)
            if all(t[j]==(1 if j in p&m else 0 if j in p else 2) for j in p|m):
                mass+=prob[a]*prob[b]*prob[c]
        require(mass==prob[0]**len(p)*prob[2]**len(m-p), "circular trit average")
    print("ok  circular scans",total,"alignments",wrap,"wraps",hits,"oppositions",mixed,"mixed circles")


def separated_phases():
    # Separate model. It is not a bound for the locked word language.
    N=1800
    b=Q(345,100)
    require(2**30*math.comb(30,10)>Q(7,2)**30, "free low-phase words")
    require(Q(4**60)*b*(2/b)**1000/(1-2/b)<Q(7,2)-b,"tail on the low phase")
    require(16<3**3 and b>3, "strict gap in phase example")
    require((N//3)+2*58//3+1 <=9*N//25 and 9*N//25+1<N//2,
            "window margins")
    f=str.maketrans("ACTG","CAGT")
    require(all(rc(x.translate(f))==rc(x).translate(f) and
                cg(x.translate(f))==1-cg(x) for x in A),"class symmetry")
    require(5*(1<<10)-9>(1<<8) and 5*(1<<10)<=(1<<16),
            "phase suffix distinction")
    x="AAAAC"*500+"AAAC"*250+"AAAAC"*500
    y="GTTT"*254+"GTTTTT"*400
    for s,letter,choices in ((x,"C",{4,5}),(y,"G",{4,6})):
        pos=[i for i,a in enumerate(s) if a==letter]
        require(set(j-i for i,j in zip(pos,pos[1:]))==choices,"spacing comparison")
    print("ok  separate infinite-range example with two maximizing phases")



def directed_score(left,reverse):
    # Reversing the full two-arm word makes the old left arm the
    # letterwise complement of the new one. Its first AT flag is unchanged.
    t=score(left.translate(tr) if reverse else left)
    raw=sum(wt[(left[i+1]+left[i]) if reverse else (left[i]+left[i+1])]
            for i in range(len(left)-1))
    require(t==raw-5*(left[0] in "AT"), "transposed terminal")
    return t


def forced_short():
    complement = lambda t: rc(t)
    opposite_pairs = {(x,rc(x)) for x in A}
    mixed = [(x,y) for x,y in itertools.product(A,repeat=2)
             if (x in "AT") != (y in "AT")]
    require(len(mixed)==8, "eight oriented noncomplementary distinct pairs")
    require(sum(Q(4**(d-3),1)/Q(33,10)**d for d in range(6,12)) < 1,
            "constant AT predecessor count")
    for x,y in mixed:
        require(wt[x+y]+wt[y+x]<=289, "weak XZX")
        for v,period,width in [(x+x,x+x+y,4),(x+y,x+y,3),(x+y+x,x+y,4)]:
            s = period*5
            require(all(v in s[j:j+width] for j in range(len(period))) and
                    rc(v) not in s and runs(s) and gq(s), "mixed periodic closure")
            z = x if x in "AT" else y
            w = C["marker"].replace("A",z)
            j = s.rindex(z)+1
            require(legal(s[:j]+w) and legal((s[:j]+w)[::-1]), "mixed exit")
    for x,y in opposite_pairs:
        z = "C" if x in "AT" else "A"
        v=x+y
        tail=x+(v+z)*5+C["marker"]
        require(legal(tail) and legal(tail[::-1]) and rc(z) not in tail,
                "self-opposite pair exit")
        require(max(score(u) for u in (y+z+x,x+z+y))<330, "weak YZX")
        for j in range(len(tail)-1):
            if tail[j:j+2]==v:
                require(j>0 and tail[j-1] in (x,z) and tail[j+2]==z, "neighbor at XY")
    for t in itertools.product("AT",repeat=3):
        v="".join(t)
        if len(set(v))==1:
            continue
        test=v*6
        require(all(v in test[j:j+5] for j in range(3)) and rc(v) not in test
                and legal(test+C["marker"]) and legal((test+C["marker"])[::-1]),
                "two-letter AT triple")
    for a,b in (("A","T"),("T","A")):
        s = 3*a+2*b+(3*a+b)*10
        require(3*b not in s and legal(s+C["marker"]) and
                legal((s+C["marker"])[::-1]),"constant AT exit")
        require(all(3*a in s[j:j+7] for j in range(len(s)-6)), "length seven")
        for reverse in (False,True):
            records=set()
            for length in range(3,7):
                for i in range(len(s)-length+1):
                    arm=s[i:i+length]
                    if 3*a in arm:
                        continue
                    v=rc(arm)
                    val=directed_score(v,reverse)
                    require(val<=441 and min(hp(d) for d in range(9,31))>=450,
                            "constant AT score bound")
                    for gap in range(3,9):
                        if val<=hp(gap):
                            continue
                        j=i-gap-length
                        if j>=0 or j+length>0:
                            start=max(j,0)
                            require(s[start:j+length]!=v[start-j:],
                                    "no later overlapping blocker")
                            continue
                        require(a+a in v and 6<=-j-v.index(a+a)<=11 and
                                b+a+a+b in v, "fixed aa predecessor")
                        records.add((i,j))
                        if length==5:
                            require(val==341 and gap==5,"constant AT hazard gap")
            require(records=={(1,j) for j in range(-13,-7)}|{(2,-8)},
                    "constant AT placements")
    print("ok  all dimer routes, alternating triples and eight AT triples")


def one_gc_exits():
    # The word v is completed by its last letter at offset 2.
    # Enumerate options independently of any chosen continuation witnesses.
    endings = ["".join(w) for k in range(4) for w in itertools.product("AT",repeat=k)]
    tried=0
    nodes=0
    worst=0
    def compatible(current,proposal,absent):
        j,w=proposal
        result=current.copy()
        for i,c in enumerate(w,j):
            if i in result and result[i]!=c:
                return None
            result[i]=c
        history="".join(result.get(i,"?") for i in range(min(result),2))
        if absent in history or not runs(history):
            return None
        return result

    @lru_cache(None)
    def gapset(value):
        require(value<=hp(200), "one-GC placement radius")
        return [d for d in range(3,200) if hp(d)<value]

    for v in map("".join,itertools.product(A,repeat=3)):
        if cg(v)!=1 or v[0]==v[2]:
            continue
        for rev in (False,True):
            tried+=1
            cases=[]
            for mid in endings:
                s=v+mid+v*80
                # Only prefixes before a possible new four-run are relevant.
                if not runs(s):
                    continue
                require(rc(v) not in s and "GGG" not in s, "periodic trial")
                # For a ball with start i, growing past the next full v cannot work.
                placements=set()
                for i in range(1,201):
                    for end in range(i+3,i+9):
                        a=s[i:end]
                        if v in a:
                            break
                        b=rc(a)
                        value=directed_score(b,rev)
                        for gap in gapset(value):
                            j=i-gap-len(b)
                            if j>=0:
                                require(s[j:j+len(b)]!=b,"internal opposition")
                            elif j+len(b)<=0 or b[-j:]==s[:j+len(b)]:
                                placements.add((j,b))
                    else:
                        raise Failure("eight-letter v coverage")
                # From offset 6 on every interval of length five contains v.
                require(all(v in s[j:j+5] for j in range(6,9)) and
                        all(v in s[j:j+8] for j in range(1,9)),"trial coverage")
                cases.append(sorted(placements))
            cases.sort(key=len)
            visited=0
            def all_blocked(x,i):
                nonlocal visited
                visited+=1
                if i==len(cases):
                    return True
                for a in cases[i]:
                    z=compatible(x,a,rc(v))
                    if z is not None and all_blocked(z,i+1):
                        return True
                return False
            require(not all_blocked(dict(enumerate(v[:2])),0),
                    "simultaneous blockers "+v+" "+str(rev))
            nodes+=visited
            worst=max(worst,visited)
            d = next(c for c in v if c in "CG")
            path = v*8
            path = path[:path.rindex(d)+1]+C["marker"]
            require(legal(path[::-1] if rev else path),"one-GC exit join")
    require(tried==40, "one-GC cases")
    print("ok  one-GC separators,",tried,"directions,",nodes,"nodes, maximum",worst)


def past_cover(v,options):
    # Read older letters right to left. At each step retain the longest
    # prefix of the known history that is a proper suffix of a trigger.
    unwanted={a*4 for a in A}|{rc(v)}
    triggers={}
    deadline={}
    for t,terms in enumerate(options):
        for i,w in terms:
            require(i<0 and i+len(w)<=2, "past trigger endpoints")
            if i+len(w)>0 and v[:i+len(w)]!=w[-i:]:
                continue
            if rc(v) in w or not runs(w):
                continue
            at_i=triggers.setdefault(i,{})
            at_i[w]=at_i.get(w,0) | 1<<t
            deadline[t]=min(deadline.get(t,0),i)
    if len(deadline)<len(options):
        return 0,0
    words={w for row in triggers.values() for w in row}
    memory={w[i:] for w in unwanted|words for i in range(1,len(w)+1)}

    def remember(w):
        while w not in memory:
            w=w[:-1]
        return w

    transitions={w:{c+w:remember(c+w) for c in A
                    if not any((c+w).startswith(y) for y in unwanted)} for w in memory}
    frontier={remember(v[:2]):(0,)}
    need=jobs=largest=0
    for i in range(-1,min(deadline.values())-1,-1):
        need |= sum(1<<j for j in deadline if deadline[j]==i)
        candidates={}
        hits=triggers.get(i,{})
        for w,masks in frontier.items():
            for z,new in transitions[w].items():
                mask=0
                for j in range(3,len(z)+1):
                    mask |= hits.get(z[:j],0)
                missing=need&~mask
                add=candidates.setdefault(new,set())
                for y in masks:
                    if y&missing==missing:
                        add.add(y|mask)
        frontier={}
        for w,masks in candidates.items():
            keep=[]
            for a in sorted(masks,key=lambda v:bin(v).count("1"),reverse=True):
                if all(a&b!=a for b in keep):
                    keep.append(a)
            if keep:
                frontier[w]=keep
        n=sum(map(len,frontier.values()))
        jobs+=n
        largest=max(largest,n)
        if n==0:
            return jobs,largest
    raise Failure("possible simultaneous failures for "+v)


def two_gc_exits():
    def triggers(v,reverse):
        limit=4 if (v,reverse) in (("CTG",False),("GAC",True)) else 3
        options=[]
        for n in range(limit+1):
            for x in itertools.product("AT",repeat=n):
                s=v+"".join(x)+v
                if not runs(s):
                    continue
                require(rc(v) not in s and "GGG" not in s,"repeat shields")
                require(legal(s[::-1] if reverse else s), "internal shield tests")
                out=set()
                for i in range(1,len(s)-1):
                    for j in range(i+3,len(s)):
                        a=s[i:j]
                        if v in a:
                            break
                        b=rc(a)
                        value=directed_score(b,reverse)
                        require(value<=hp(300), "two-GC span")
                        for d in range(3,300):
                            if hp(d)>=value:
                                continue
                            start=i-d-len(b)
                            if start<0 and start+len(b)<=2:
                                out.add((start,b))
                options.append(out)
        return options

    total=maximum=tried=0
    for v in map("".join,itertools.product(A,repeat=3)):
        if cg(v)!=2 or v[0]==v[2] or ('C' in v and 'G' in v and v[1] not in 'AT'):
            continue
        for rev in (False,True):
            tried+=1
            cases=triggers(v,rev)
            jobs,largest=past_cover(v,cases)
            total+=jobs
            maximum=max(maximum,largest)
            a=next(c for c in v if c in "AT")
            path=v*8
            path=path[:path.rindex(a)+1]+C["marker"].replace("A",a)
            require(legal(path[::-1] if rev else path),"two-GC exit join")
            for r in range(3):
                w=(v*3)[r:r+4]
                if "G" in v and "C" in v:
                    for m in range(5):
                        # Any possible partner of a pure period fragment
                        # of length three or four lies between two copies.
                        for t in map("".join,itertools.product("AT",repeat=m)):
                            require(all(rc(w[:k]) not in v+t+v or
                                directed_score(rc(w[:k]),rev)<=330
                                for k in (3,4)), "period facing a separator")
    require((tried,total,maximum)==(24,1193572,33852),"two-GC node totals "+str((tried,total,maximum)))
    guards=["","A","AAA"]
    W=C["marker"]
    for v in map("".join,itertools.product(A,repeat=3)):
        require(any(legal(W+x+v+y+W) for x in guards for y in guards),
                "all triples in marked case")
    print("ok  two-GC shields,",tried,"directions,",total,"retained records, max",maximum)


def adjacent_mixed():
    for rev in (False,True):
        for x,y in (("G","C"),("C","G")):
            for a in "AT":
                b=rc(a)
                for v in (x+y+a,a+x+y):
                    q=v*32
                    require(rc(v) not in q and legal(q[::-1] if rev else q),
                            "mixed trial")
                    for i in range(1,72):
                        for k in (3,4):
                            arm=q[i:i+k]
                            if v in arm:
                                continue
                            w=rc(arm)
                            val=directed_score(w,rev)
                            require(val<=min(hp(g) for g in range(30,33)), "mixed radius")
                            for g in range(3,30):
                                if val<=hp(g):
                                    continue
                                d=k+g-i
                                if d<=0:
                                    require(q[-d:-d+k]!=w,"no internal mixed partner")
                                elif d>=k-2 and (d>=k or w[d:]==v[:k-d]):
                                    if v[0] in "CG":
                                        require((w==x+y+b and 3<=d<=6) or
                                                (w==x+y+b+x and 3<=d<=14),
                                                "mixed prefix predecessor")
                                    else:
                                        require((w==b+x+y and 3<=d<=7) or
                                                (w==y+b+x+y and 4<=d<=14),
                                                "opposed first letter")
                    tail=q[:q.rindex(a)+1]+C["marker"].replace("A",a)
                    require(legal(tail[::-1] if rev else tail), "mixed period exit")
    b=Q(33,10)
    require(sum(4**(d-3)*b**(-d) for d in range(3,7))+
            sum(4**(d-4)*b**(-d) for d in range(7,15))<1 and
            sum(4**(d-3)*b**(-d) for d in range(3,14))<1,
            "two mixed backward counts")
    print("ok  adjacent unlike GC, directed predecessors and paired absences")


def weak_runs():
    alphabet="AT"
    def ws(i):
        return map("".join,itertools.product(alphabet,repeat=i))
    @lru_cache(None)
    def internal(b,t,rev):
        # The second arm lies in the pure tail or starts before it.
        # In a matching pair the first arm uses at most two tail letters.
        m=len(b)
        w=b+t*(m+20)
        if not runs(w):
            return False
        for k in range(5,m+3):
            for i in range(m):
                a=w[i:i+k]
                opposite=rc(a)
                j=w.find(opposite,i+k+3)
                while j>=0 and j-i-k<30+len(t):
                    if directed_score(a,rev)>hp(j-i-k):
                        return False
                    j=w.find(opposite,j+1)
        return True

    @lru_cache(None)
    def hits(i,a,rev):
        z=rc(a)
        val=directed_score(z,rev)
        require(val<=hp(30), "weak external radius")
        return {(i-g-len(a),z) for g in range(3,30) if i-g<=-1 and hp(g)<val}

    @lru_cache(None)
    def tries(u,m,rev):
        out=[]
        for i in range(4):
            for p in ws(i):
                b=u+p
                for t in ("AAT","AAAT","TTA","TTTA"):
                    if not internal(b,t,rev):
                        continue
                    w=b+20*t
                    placed=set()
                    for k in range(5,m+1):
                        for j in range(len(u)+1,30+k):
                            placed.update(hits(j-k,w[j-k:j],rev))
                    out.append((rc(u+(p+t)[0]),placed))
        require(out, "internally legal pure continuation")
        return out

    def prune(pool,m,rev):
        pieces={w[i:j] for w in pool for i in range(len(w)) for j in range(i+5,len(w)+1)}
        endings={w[i:] for w in pool for i in range(len(w))}
        def possible(u):
            trials=[[(j,a) for j,a in h if a in pieces]
                    for word,h in tries(u,m,rev) if word not in endings]
            trials.sort(key=len)
            def dfs(old,i):
                if i==len(trials):
                    return True
                if any(all(old.get(d)==c for d,c in enumerate(w,j))
                       for j,w in trials[i]):
                    return dfs(old,i+1)
                for j,w in trials[i]:
                    if not all(old.get(d,c)==c for d,c in enumerate(w,j)):
                        continue
                    past=old.copy()
                    past.update(enumerate(w,j))
                    s="".join(past.get(d,"?") for d in range(min(past),-1))
                    if all(len(a)<5 or a in pieces for a in s.split("?")) and dfs(past,i+1):
                        return True
                return False
            return dfs({},0)
        return {u for u in pool if possible(u)}

    for t in ("AAT","AAAT","TTA","TTTA"):
        triples={(t*2)[i:i+3] for i in range(len(t))}
        require(not triples & {rc(a) for a in triples}, "oriented AT tail")
    for rev in (False,True):
        for j in range(1,5):
            for u in ws(j):
                if runs(u):
                    tries(u,4,rev)
        for m,amounts in ((5,(26,4,0)),(6,(74,36,18))):
            pool={u for j in range(5,m+1) for u in ws(j) if runs(u)}
            require(len(pool)==amounts[0], "initial pure run types")
            for number in amounts[1:]:
                pool=prune(pool,m,rev)
                require(len(pool)==number,"pure run pruning "+str((m,rev,len(pool))))
            if m==6:
                keep={u for u in pool if len(u)==6}|{"ATAAA","TATTT"}
                require(len(keep)==12 and keep<=pool, "twelve pure types")
                for u in keep:
                    best=False
                    for y,h in tries(u,m,rev):
                        if any(a.endswith(y) for a in pool):
                            continue
                        earlier={(i-j,a) for j,w in h for a in pool for i in range(len(a))
                                 if a.startswith(w,i) and i-j>len(a)}
                        if all(a in keep for d,a in earlier):
                            cost=sum(Q(4**(d-len(a)),1)*Q(10,33)**d for d,a in earlier)
                            if cost<Q(1,20):
                                best=True
                                break
                    require(best,"pure predecessor closure "+u)
    print("ok  weak runs, two removals", (26,4,0),(74,36,18),", twelve predecessor types")


def original_orientation(graph):
    # This is a fixed bit table audit. There is no state iteration or new graph.
    require(len(graph)==2**19, "eleven-window bitmap size")
    def allowed(i):
        return (graph[i>>3]>>(i&7))&1
    def encoded(w):
        return int(w.translate(str.maketrans("ACGT","0123")),4)
    def back(i,k):
        r=0
        for j in range(k):
            r=4*r+3-i%4
            i//=4
        return r
    reverse5 = [back(i,5) for i in range(4**5)]
    reverse6 = [back(i,6) for i in range(4**6)]
    mask = (4**11-1)//3
    total=no_cc=0
    for i in range(4**11):
        if not allowed(i):
            continue
        total += 1
        require(not allowed((reverse6[i%4096]<<10) + reverse5[i>>12]),
                "opposite windows")
        c = i & ~(i>>1) & mask
        g = (i>>1) & ~i & mask
        no_cc += int(not (c & (c>>2)))
        require(not (g & (g>>2) & (g>>4)), "GGG in window")
        changes = i ^ (i>>2)
        same = ~(changes | (changes>>1)) & ((4**10-1)//3)
        require(not (same & (same>>2) & (same>>4)), "four-run in window")
    require((total,no_cc)==(1385609,508167) and Q(339,100)**11>no_cc,
            "words without CC")
    for a in ("GGTGG","GGAGG"):
        require(not any(allowed((encoded(a)<<12)+i) for i in range(4096)),
                "five-letter exceptions")
    first = ("GTGG","GGTG")
    other = ("GAGG","GGAG")
    require(all(score(x)<hp(11) and score(x)<=473
                for x in first+other+tuple(map(rc,first+other))) and
            min(hp(d) for d in range(11,31))>=474, "four-letter cost limit")
    for u in ("CCACC","CCTCC"):
        for i in range(3):
            v = u[i:i+3]
            require(max(score(v),score(rc(v)))<=330, "weak triples")
    nums=[]
    for diff in range(10):
        count=0
        for a,b in list(itertools.product(first,other))+list(itertools.product(other,first)):
            if diff<4 and a[diff:]!=b[:4-diff]:
                continue
            for mid in itertools.product(A,repeat=max(0,diff-4)):
                w=a[:diff]+"".join(mid)+b
                if len(w)>=11:
                    passed = all(allowed(encoded(w[i:i+11])) for i in range(len(w)-10))
                else:
                    passed = any(allowed((encoded(w)<<(2*(11-len(w))))+i)
                                 for i in range(4**(11-len(w))))
                if passed:
                    count+=1
                    require(diff>=6 and "CC" in w[4:-4], "paired blockers require CC")
        nums.append(count)
    require(nums==[0,0,0,0,0,0,1,13,23,79], "possible paired blockers")
    b = Q(33,10)
    require(4*b**-6*sum((4/b)**i for i in range(4))**2<1, "CC chain")
    print("ok  original window table,",no_cc,"without CC, possible blocker pairs",nums)


def bad_input_tests(lean, inputs, bitmap):
    with tempfile.TemporaryDirectory(prefix="round14-") as directory:
        for option, name in [("--model",lean),("--data",inputs),("--graph",bitmap)]:
            copy = Path(directory)/name.name
            a = bytearray(name.read_bytes())
            a[len(a)//2] ^= 1
            copy.write_bytes(a)
            args = [sys.executable,"-I","-B",str(Path(__file__).resolve()),
                    "--model",str(lean),"--data",str(inputs),"--graph",str(bitmap),
                    option,str(copy)]
            run = subprocess.run(args,capture_output=True,text=True,timeout=30)
            require(run.returncode==1 and "invalid SHA-256 for "+name.name in run.stderr,
                    "tamper test " + name.name)
            print("ok  single-bit change to",name.name,"failed with status",run.returncode)


def coded_shift_checks():
    # Equations (24)--(26). These tests are on a different shift.
    # No finite replay decides halting. The stage inputs exercise both
    # zero increments and jumps in the integer formula.
    d = 1024
    left, right, pair = "AAA", "TTT", "CG"
    require(rc(left)==right and rc(pair)==pair,"slot involution")
    rows = {(x,1):1 for x in "CG"}
    for i in range(2,129):
        nxt = {}
        for (u,m),t in rows.items():
            for x in ("CG" if i==128 else "ACGT"):
                if u==x+x or (i in (2,128) and x==u[-1]):
                    continue
                key = ((u+x)[-2:],m+int(x in "CG"))
                nxt[key] = nxt.get(key,0)+t
        rows = nxt
    L = sum(t for (u,m),t in rows.items() if m==64)
    require(L==1711722105630493839182077818897419048342656104639164135475544811502458984,
            "chunk count")
    require(L**8*2**1048>7**1048 and Q(7,2)>Q(C["loop_envelope"]),
            "noncomputable example growth versus list")
    require(d+6+2*5==1040 and d+6+2*9==1048 and
            2*1048<5*(512+2*5) and 5*(512+2*9)<3*1040,"slot GC margins")
    require(score(left+pair)==556 and max(hp(i) for i in range(3,7))<556,
            "short slot tests")
    require(1048 < 30*2**6 and 2606<105*25 and
            max(hp(i) for i in range(3,31))==632, "slot logarithmic envelope")
    require(217*5+683>630+105*6 and 217*7+344>630+105*6 and
            4*217>105,"long slot tests by induction")
    data = "GATC"*(d//4)
    require(cg(data)==512 and len(data)==d,"example data word")
    def slot(m):
        return left+pair*m+right
    def occurrences(s,u):
        i = s.find(u)
        while i>=0:
            yield i
            i = s.find(u,i+1)
    def pair_passes(s,rules):
        for u,limit in rules:
            earlier = tuple(occurrences(s,u))
            if not earlier:
                continue
            for j in occurrences(s,rc(u)):
                if any(3<=j-i-len(u)<=limit for i in earlier):
                    return False
        return True
    def alternates(levels):
        for j in range(1,max(levels)+1):
            t = [k==j for k in levels if k>=j]
            if any(a==b for a,b in zip(t,t[1:])):
                return False
        return True
    total=0
    for increments in ({},{2:1,4:8,5:4}):
        # A supplied j entry stands for 2**j c_j.
        h = {k:2*k+1+2*sum(v for j,v in increments.items() if j<=k)
             for k in range(1,17)}
        G = {k:2**(k-1)*d+sum(2**(k-1-j)*(6+2*h[j]) for j in range(1,k))
             for k in h}
        mass = sum((Q(v,2**j) for j,v in increments.items()),Q(0))
        tail = Q(2*(16+2)+1+2*sum(increments.values()),2**16)
        require(mass<=1 and sum(Q(m,2**k) for k,m in h.items())+tail==5+4*mass,
                "slot geometric sum and tail")
        rules=[]
        for k,m in h.items():
            require(m>=2*k+1 and m%2==1 and G[k]+6<=1048*2**(k-1),
                    "slot spacing")
            for u,loss in ((slot(m),217*(2*m-1)+683),(pair*(m+1)+right,217*(2*m+1)+344)):
                require(score(u)>=loss>hp(G[k]),"selected long pairs really negative")
                rules.append((u,G[k]))
            for J in (0,1,7):
                require(4*J*Q(2,2**k)==Q(8*J,2**k),"height shift of denominator")
        rules.extend((left+pair*j,4 if 2*j+3 in h.values() else 6)
                     for j in range(1,(h[16]-1)//2))
        require(all(sum(len(w)==i for w,n in rules)<=3 for i in {len(w) for w,n in rules}),
                "per-length arm lists")
        for m in range(3,h[16]+1):
            require(pair_passes(slot(m),rules)==(m in h.values()),"height selection")
            if m%2==0:
                require(pair_passes(slot(m)[:-1],rules),"prefix before dead end")
        for length in range(1,6):
            for levels in itertools.product(range(1,4),repeat=length):
                w=data.join(slot(h[k]) for k in levels)
                require(runs(w) and "GGG" not in w and w.count("AAA")==length and
                        w.count("TTT")==length, "actual anchors")
                require(pair_passes(w,rules)==alternates(levels),"level test by actual gaps")
                total+=1
        levels=[(i & -i).bit_length() for i in range(1,33)]
        require(alternates(levels) and pair_passes(data.join(slot(h[k]) for k in levels),rules),
                "dyadic sequence gap positions")
    print("ok  auxiliary four-letter coding, chunk count, dead ends and",total,"level strings")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--model",type=Path,default=HERE.parent/"formal/DNA/SantaLucia.lean")
    parser.add_argument("--data",type=Path,default=HERE/"certificates/inputs.json")
    parser.add_argument("--graph",type=Path,
                        default=HERE.parent/"capacity_tightening_r9/certificates/graph.bin")
    args = parser.parse_args()
    bitmap = fetch(args.graph,R9GRAPH)
    model_checks(fetch(args.model, LOCK),fetch(args.data, DATA))
    rational_checks()
    periodic_flux_checks()
    conflict_check()
    examples()
    marker_checks()
    gluing_check()
    separated_phases()
    moments_checks()
    independent_enumeration()
    asymmetric_scans()
    circular_scans()
    forced_short()
    one_gc_exits()
    two_gc_exits()
    adjacent_mixed()
    weak_runs()
    coded_shift_checks()
    original_orientation(bitmap)
    bad_input_tests(args.model,args.data,args.graph)
    print("PASS  Round 14 finite checks. The analytic proofs require review.")


if __name__ == "__main__":
    try:
        main()
    except (Failure,OSError,ValueError) as err:
        print("FAIL ",err,file=sys.stderr)
        sys.exit(1)
