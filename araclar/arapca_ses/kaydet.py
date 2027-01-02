# kaydet.py : is.json'daki satir ve kelimeleri acik lisansli Arapca ses modeliyle okutur (yalniz onnx dosyasi; indirilen kod calismaz)
# cikti: ham/<n>.i16 (24 kHz, 16 bit) ve ham/<n>.json [anahtar, ses, baslangic, uzunluk, tek, [sureler]]
import os,sys
DEPO=os.path.abspath(os.path.join(os.path.dirname(__file__),'..','..'))+'/';CAL=os.environ.get('ARSES',os.path.join(os.path.expanduser('~'),'arapca_ses'))+'/'  # CAL: depo disinda calisma klasoru
import json,time,multiprocessing as mp
K=CAL;T0=time.time();SN=540
def calis(a):
    n,L=a
    import numpy as np,onnxruntime as ort
    o=ort.SessionOptions();o.intra_op_num_threads=1;o.inter_op_num_threads=1
    S=ort.InferenceSession(K+'tiny/onnx/model.onnx',o,providers=['CPUExecutionProvider']);V=json.load(open(K+'tiny/onnx/model.json'))['voices']
    f=open(K+'ham/%d.i16'%n,'wb');X=[];H=[];y=0;one=lambda v:np.array([v],dtype=np.float32)
    for j in L:
        if time.time()-T0>SN:break
        try:
            a,d=S.run(None,{'tokens':np.array([j['i']],dtype=np.int64),'stress':np.array([j['b']],dtype=np.int64),'voice':np.array([V.index(j['v'])],dtype=np.int64),'speed':one(j['s']),'pitch_shift':one(0),'pitch_range':one(1)})
            a=np.nan_to_num(a[0]);a=(a/max(1e-6,float(np.abs(a).max()))*.9*32767).astype('<i2');f.write(a.tobytes())
            X.append([j['k'],j['v'],y,len(a),j['t'],[] if j['t'] else np.round(np.asarray(d).reshape(-1),2).tolist()]);y+=len(a)
        except Exception as e:H.append([j['k'],repr(e)[:120]])
    f.close();json.dump(X,open(K+'ham/%d.json'%n,'w'));return n,len(X),len(L),y/24000,H
if __name__=='__main__':
    os.makedirs(K+'ham',exist_ok=True);I=json.load(open(K+'is.json'))['is']
    I.sort(key=lambda j:(j['t'],j['v']!='sm3' if j['t'] else False))  # once satirlar, sonra kelimeler (sm3), sure kalirsa kelimeler ikinci sesle
    with mp.Pool(4) as p:R=p.map(calis,[(n,I[n::4]) for n in range(4)])
    for r in R:print(r[0],'yapilan',r[1],'/',r[2],'%.0f sn ses'%r[3],'hata',len(r[4]),r[4][:3])
    print('toplam ses %.2f saat, sure %.0f sn'%(sum(r[3] for r in R)/3600,time.time()-T0))
