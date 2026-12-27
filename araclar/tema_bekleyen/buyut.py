import sys,os,time;sys.path.append(os.path.join(os.path.dirname(os.path.abspath(__file__)),'py'))
import ncnn,numpy as np
from PIL import Image
m=sys.argv[1];D=os.path.dirname(os.path.abspath(__file__))
n=ncnn.Net();n.opt.use_fp16_arithmetic=False;n.opt.use_fp16_storage=False;n.opt.use_fp16_packed=False;n.opt.num_threads=int(sys.argv[2]);n.load_param(D+'/m/'+m+'.param');n.load_model(D+'/m/'+m+'.bin')
for k in sys.argv[4:]:
    t=time.time();a=np.asarray(Image.open(D+'/in/'+k+'.png').convert('RGB')).astype('float32')/255;a=np.pad(a,((8,8),(8,8),(0,0)),'edge')
    b=np.ascontiguousarray(a.transpose(2,0,1));g=ncnn.Mat(b).clone();e=n.create_extractor();e.input('data',g);_,o=e.extract('output');o=np.array(o,copy=True).transpose(1,2,0)[32:-32,32:-32]
    Image.fromarray((o.clip(0,1)*255).round().astype('uint8')).save(D+'/'+sys.argv[3]+'/'+k+'.png');print(k,o.shape,round(time.time()-t,1),flush=True)
