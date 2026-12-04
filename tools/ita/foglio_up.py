import sys
from PIL import Image
nomi=sys.argv[2:]; out=sys.argv[1]
ims=[Image.open('/home/claude/strumenti/ita/out_up/%s.png'%n) for n in nomi]
w=420; per=4 if ims[0].width<ims[0].height else 3
if ims[0].width>ims[0].height: w=560
h=int(w*ims[0].height/ims[0].width)
rows=(len(ims)+per-1)//per
F=Image.new('RGB',(w*per,h*rows),'white')
for i,im in enumerate(ims):
    F.paste(im.resize((w,h),Image.LANCZOS),((i%per)*w,(i//per)*h))
F.save(out,quality=88)
