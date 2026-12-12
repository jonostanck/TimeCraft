from pathlib import Path
from PIL import Image,ImageDraw,ImageFont,ImageEnhance
import numpy as np, json,csv,shutil,hashlib,collections,colorsys,re,math,zipfile,random,itertools
from scipy import ndimage as ndi
R=Path('/mnt/data'); OLD=R/'TimeCraft_v1.3'; P=R/'TimeCraft_v1.4'; shutil.copytree(OLD,P,dirs_exist_ok=True)
A=P/'art/production'; C=P/'content'; B=P/'art/reference/production_boards'; N=Image.Resampling.NEAREST; L=Image.Resampling.LANCZOS
I={p.stem:Image.open(p).convert('RGB') for p in B.glob('*.png')}
for k in ['environment','items','items_meat','hero','pets','ui','core','extended','art_bible']: I[k]=I[k].resize((1408,1056),L)
catalog=json.loads((C/'catalog.json').read_text()); manifest=json.loads((C/'assets_manifest.json').read_text()); items={x['id']:x for x in catalog['items']}; manifests={x['id']:x for x in manifest}
s=(OLD/'tools/build_working_pack.py').read_text(); exec(s[s.index('source={}; tile_source='):s.index('# Helpers: cut backgrounds')]);
# Coordinates are visual bounding boxes at the original board scale, not equal divisions of labeled panels.
# Full, isolated silhouettes on the approved unlabeled source atlas are preferred over labeled boards.
# Hand-checked explicit regions; coordinates include 2-4 px of background when available.
def rectmap(dst,board, entries):
 for name,b in entries.items():dst[name]=(board,b)
rectmap(source,'initial_sprites',{
'emerald':(375,459,433,528),'diamond':(303,459,368,530),'iron_ingot':(83,466,153,525),'gold_ingot':(155,463,224,525),'copper_ingot':(227,464,299,525),'netherite_ingot':(437,463,507,525),'coal':(11,462,77,527),'amethyst':(512,461,570,529),'rock_crystal':(573,461,640,530),'redstone':(645,473,708,528),'lapis_lazuli':(711,463,771,529),'netherite_scrap':(847,466,922,524),
'wooden_pickaxe':(12,372,82,450),'stone_pickaxe':(82,372,153,450),'iron_pickaxe':(153,372,222,450),'golden_pickaxe':(221,372,290,450),'diamond_pickaxe':(290,372,357,450),'netherite_pickaxe':(356,371,430,450),
'wooden_axe':(436,372,504,450),'stone_axe':(503,372,562,450),'iron_axe':(562,372,621,450),'golden_axe':(621,372,678,450),'diamond_axe':(678,372,740,450),
'wooden_shovel':(749,372,818,450),'stone_shovel':(815,372,876,450),'iron_shovel':(874,372,938,450),'diamond_shovel':(935,372,996,450),'netherite_shovel':(994,371,1061,450),
'iron_sword':(1064,368,1148,450),'golden_sword':(1145,368,1214,450),'diamond_sword':(1210,368,1281,450),'netherite_sword':(1270,366,1343,450),'fishing_rod':(1349,367,1441,450),'compass':(1446,371,1528,447),
'apple':(11,734,80,808),'golden_apple':(87,734,155,809),'carrot':(163,730,236,809),'potato':(238,741,308,805),'wheat':(312,728,392,810),'wheat_seeds':(399,736,460,805),'beetroot':(466,733,527,809),'sweet_berries':(530,733,604,806),'melon_slice':(608,729,673,808),'pumpkin_pie':(682,739,758,806),'cake':(768,735,852,808),'cooked_beef':(861,729,938,808),'raw_chicken':(941,733,1009,808),'raw_cod':(1016,733,1081,808),'raw_salmon':(1082,737,1154,809),'mushroom_stew':(1157,747,1227,802),'milk':(1366,735,1439,810),'honey':(1445,734,1502,811),
'chest':(12,639,81,714),'lantern':(317,636,367,712),'oak_door':(713,635,771,715),'oak_fence':(638,637,709,711),'flower_pot':(952,635,1016,713),'sign':(567,639,632,711),'banner':(249,633,303,715),
'oak_sapling':(1031,277,1094,351),'sweet_berries':(1220,286,1280,351),'dandelion':(1286,296,1335,352),'pink_tulip':(1344,293,1396,351),'decorative_fly_agaric':(1403,294,1463,352),'porcini':(1469,295,1521,351)})
rectmap(source,'items',{'shears':(38,665,98,718),'golden_shovel':(733,529,801,584),'netherite_axe':(1337,532,1396,583),'raw_beef':(428,263,470,308),'raw_porkchop':(528,263,570,308),'cooked_porkchop':(577,263,622,308),'cooked_chicken':(680,263,720,308),'cookie':(859,264,904,310),'cake_slice':(904,261,949,310),'pumpkin':(762,263,806,310),'fish_treat':(0,0,1,1)})
# Reuse original food board for actual fish treat bowls; no captions.
rectmap(source,'items_meat',{'fish_treat':(428,263,474,304),'tropical_fish_treat':(479,263,527,304)})
# Use full square faces from environment sheet (avoid sampling the panel edge).
for names,xs,y in [('grass_block dirt path_block rooted_dirt podzol sand red_sand gravel clay mud',[52,121,188,257,324,388,454,518,584,648],120),('stone cobblestone deepslate granite diorite andesite tuff calcite obsidian snow',[53,122,189,257,324,388,454,518,584,649],221)]:row(tile_source,'environment',names,xs,y,52)
for tier,xs in zip(['wooden','stone','iron','golden','diamond','netherite'],[[42,98,153,216],[314,372,431,489],[546,600,654,704],[755,810,867,921],[970,1024,1078,1132],[1194,1254,1310,1370]]):
 for part,x in zip(['helmet','chestplate','leggings','boots'],xs):source[tier+'_'+part]=('items',(x-23,804,x+23,852))
# Pixel-precise source bands (measured on the normalized 1408x1056 board).
precise_refs=set()
def exact_row(dst,board,names,spans,y1,y2,transparent=False):
 for name,(x1,x2) in zip(names.split(),spans):
  ref=(board,(x1,y1,x2,y2));dst[name]=ref
  if transparent:precise_refs.add(ref)
exact_row(tile_source,'environment','grass_block dirt path_block rooted_dirt podzol sand red_sand gravel clay mud',[(27,79),(95,146),(163,215),(232,282),(298,348),(363,411),(426,472),(486,530),(543,585),(598,642)],96,147)
exact_row(tile_source,'environment','stone cobblestone deepslate granite diorite andesite tuff calcite obsidian snow',[(28,78),(96,146),(165,215),(233,283),(297,345),(360,407),(421,466),(478,525),(538,582),(595,643)],196,247)
exact_row(tile_source,'environment','oak_log birch_log spruce_log jungle_log cherry_log acacia_log dark_oak_log mangrove_log warped_stem',[(670,706),(714,750),(757,791),(799,835),(844,879),(888,923),(933,965),(978,1013),(1022,1058)],94,140)
exact_row(tile_source,'environment','oak_planks birch_planks spruce_planks jungle_planks cherry_planks',[(1091,1137),(1154,1200),(1216,1262),(1278,1324),(1342,1389)],94,139)
exact_row(tile_source,'environment','acacia_planks dark_oak_planks mangrove_planks crimson_planks warped_planks',[(1092,1138),(1155,1199),(1218,1262),(1281,1326),(1345,1390)],165,207)
exact_row(tile_source,'environment','bricks stone_bricks glass white_stained_glass_pane quartz_block glowstone',[(674,717),(730,773),(785,827),(837,879),(889,931),(944,987)],222,263)
exact_row(tile_source,'environment','coral_block shell_block orange_terracotta white_terracotta cactus_block moss_block azalea_roots seagrass_block kelp_block',[(21,67),(80,123),(137,182),(195,242),(254,298),(310,352),(364,407),(419,462),(473,509)],352,397)
exact_row(tile_source,'environment','basalt blackstone end_stone purpur_block',[(548,590),(611,653),(674,718),(738,783)],351,395)
exact_row(tile_source,'environment','emerald_ore diamond_ore iron_ore gold_ore copper_ore coal_ore redstone_ore lapis_ore amethyst_cluster crystal_block ancient_debris',[(825,864),(877,917),(929,969),(982,1022),(1033,1072),(1083,1122),(1134,1174),(1186,1226),(1244,1281),(1298,1337),(1350,1389)],387,425)
exact_row(tile_source,'environment','cracked_stone mossy_stone cracked_stone_bricks mossy_stone_bricks cracked_cobblestone mossy_cobblestone',[(105,150),(177,221),(330,374),(398,442),(546,590),(613,657)],502,542)
exact_row(tile_source,'environment','cracked_bricks mossy_bricks cracked_deepslate cracked_obsidian mossy_obsidian',[(107,153),(177,223),(330,375),(547,591),(615,658)],584,625)
exact_row(tile_source,'environment','oak_leaves spruce_leaves jungle_leaves cherry_leaves',[(750,803),(820,872),(889,942),(959,1015)],701,752)
exact_row(source,'environment','vines lily_pad coral_piece sponge stalactite stalagmite',[(1030,1078),(1092,1141),(1151,1202),(1214,1266),(1288,1324),(1350,1384)],695,752,True)
# Preserve both boots and disconnected armor pieces. All intervals are isolated cells.
armor_spans=[(29,73),(79,142),(153,200),(207,251),(279,319),(324,393),(393,444),(445,489),(514,554),(560,618),(623,661),(671,713),(732,771),(770,830),(839,879),(886,930),(949,990),(995,1062),(1063,1107),(1112,1156),(1179,1230),(1233,1284),(1295,1346),(1347,1390)]
exact_row(source,'items',' '.join(t+'_'+part for t in ['wooden','stone','iron','golden','diamond','netherite'] for part in ['helmet','chestplate','leggings','boots']),armor_spans,810,850,True)
precise_refs.add(source['wheat_seeds'])
precise_refs.add(source['fishing_rod'])
# Correct item reference for the sheep wool textures and the bell.
source['white_wool']=('items',(1200,98,1254,156));source['black_wool']=('items',(1271,98,1324,156))
source['small_bell']=('initial_sprites',(1391,637,1441,711))
# Crop the top left scene swatch rather than a brick from the building set.
# Better llama crop; top boundary from board is above y=800, label starts at 835.
for name,x in [('llama_white',421),('llama_brown',472),('llama_gray',522)]:pet_sources[name]=('pets',(x-22,800,x+22,834))
# Use isolated actual creatures, preserving relative silhouettes and color; original sheet has no typography.
rectmap(pet_sources,'initial_sprites',{'chicken_white':(23,165,108,253),'cow_spotted':(118,159,236,254),'pig_pink':(240,175,334,254),'sheep_white':(340,169,435,255),'wolf_gray':(445,165,531,255),'cat_ginger':(537,173,624,255),'rabbit_brown':(630,168,718,255),'bee_gold':(737,167,820,251),'axolotl_pink':(827,186,932,251),'cod':(941,186,1016,243),'turtle':(1025,178,1120,251),'panda_normal':(1134,172,1224,254),'fox_ginger':(1223,176,1325,249),'horse_brown':(1330,151,1426,254),'parrot_red':(1426,154,1521,256)})
egg_sources['polar_bear']=('pets',(1063,856,1093,883))
# Safe subregions for labeled creature rows and hero frames are restricted before foreground segmentation.
for table in (pet_sources,egg_sources):
 for id,(b,box) in list(table.items()):
  if b=='pets' and table is pet_sources:
   x1,y1,x2,y2=box; cy=(y1+y2)/2
   yrange=min([(149,189),(331,366),(497,532),(648,680),(800,834)],key=lambda z:abs(sum(z)/2-cy));table[id]=(b,(x1-2,yrange[0],x2+2,yrange[1]))
# UI components re-extracted from their real illustration cells, not the label bands.
rectmap(ui_sources,'ui',{'slot_empty':(312,335,375,401),'slot_active':(390,335,457,401),'slot_locked':(470,335,530,401),'cart':(925,788,971,821),'torch':(740,708,765,749),'chest_closed':(313,711,353,751),'chest_open':(468,710,511,749),'heart_full':(17,470,40,492),'heart_half':(43,470,66,492),'heart_empty':(70,470,94,492)})
ui_sources['torch']=source['torch'];ui_sources['cart']=('ui',(925,788,971,821));
precise_refs.update([ui_sources['slot_empty'],ui_sources['slot_active'],ui_sources['slot_locked'],ui_sources['cart']])
for name,x in zip('casual_explorer_a casual_adventurer_b creative builder winter jungle farmer miner iron_armor gold_armor diamond_armor netherite_armor'.split(),[90,201,313,425,537,647,758,871,1003,1118,1225,1336]):
 hero_sources[name]=('hero',(x-42,402,x+42,476));precise_refs.add(hero_sources[name])
# Robust segmentation at source scale. Estimate background from the dark border, discard long panel rules,
# choose the main connected silhouette by area and center, retain nearby small legitimate pieces.
raw_cache={}; cut_stats=collections.Counter();
def raw_extract(ref,opaque=False):
 key=(ref,opaque)
 if key in raw_cache:return raw_cache[key].copy()
 b,box=ref; x1,y1,x2,y2=map(round,box); src=I[b]; x1=max(0,x1);y1=max(0,y1);x2=min(src.width,x2);y2=min(src.height,y2)
 if x2<=x1 or y2<=y1:raise ValueError(ref)
 im=src.crop((x1,y1,x2,y2)).convert('RGBA'); a=np.array(im); rgb=a[:,:,:3].astype(float); h,w=rgb.shape[:2]
 border=np.concatenate([rgb[:2].reshape(-1,3),rgb[-2:].reshape(-1,3),rgb[:,:2].reshape(-1,3),rgb[:,-2:].reshape(-1,3)]); low=border[border.mean(1)<55]; bg=np.median(low if len(low)>5 else border,axis=0); dist=np.linalg.norm(rgb-bg,axis=2); lum=rgb.mean(2)
 # Low-contrast dark shades can be kept inside the foreground silhouette, but dark board background is not opaque.
 fg=(dist>30)&((lum>35)|(rgb.max(2)-rgb.min(2)>22));
 # remove border-spanning flat purple/gray rules, only near crop edges and only for non-full texture sprites
 if not opaque and b!='initial_sprites':
  for axis in (0,1):
   z=fg if axis==0 else fg.T; cr=rgb if axis==0 else rgb.transpose(1,0,2); hh,ww=z.shape
   for j in range(hh):
    if j>hh*.19 and j<hh*.81:continue
    if z[j].sum()>ww*.78:
     rr=cr[j][z[j]]; spread=np.mean(np.std(rr,axis=0));
     # long nearly uniform line, common board border pattern
     if spread<34 and (j<hh*.18 or j>hh*.82):z[j]=False
 # Small dilation connects one-pixel shading islands; components ranked by area and closeness to center.
 lab,n=ndi.label(ndi.binary_dilation(fg,iterations=1),np.ones((3,3))); counts=np.bincount(lab.ravel()); candidates=[]
 for k in range(1,n+1):
  mask=(lab==k)&fg; yy,xx=np.where(mask)
  if len(xx)<3:continue
  bw=xx.max()-xx.min()+1;bh=yy.max()-yy.min()+1; distc=((xx.mean()-w/2)/(w/2+1))**2+((yy.mean()-h/2)/(h/2+1))**2
  if not opaque and b!='initial_sprites' and ((bw>0.72*w and bh<max(3,h*.10)) or (bh>.72*h and bw<max(3,w*.10))):continue
  score=len(xx)/(1+distc*3)
  candidates.append((score,k,len(xx),bw,bh))
 if not candidates:
  # fallback can preserve an intentionally dark source, but flag it explicitly
  cut_stats['weak_segmentation']+=1; raw_cache[key]=im; return im.copy()
 k=max(candidates)[1]; main=lab==k
 if opaque:
  yy,xx=np.where(main&fg); xa,xb,ya,yb=xx.min(),xx.max()+1,yy.min(),yy.max()+1
  # For square tiles take the actual opaque face, not the surrounding art board. Avoid border fragments.
  if (xb-xa)<w*.5 or (yb-ya)<h*.5:xa,xb,ya,yb=1,w-1,1,h-1
  out=im.crop((int(xa),int(ya),int(xb),int(yb)));raw_cache[key]=out;return out.copy()
 # Keep nearby detached details (rod hook, animal legs), not text in the margin. Fill enclosed dark details.
 mask=(main&fg); yy,xx=np.where(mask); xa,xb,ya,yb=xx.min(),xx.max(),yy.min(),yy.max();
 for _,j,area,bw,bh in candidates:
  if j==k or area<max(3,mask.sum()*.025):continue
  cm=(lab==j)&fg; ys,xs=np.where(cm); dx=max(xa-xs.max(),xs.min()-xb,0);dy=max(ya-ys.max(),ys.min()-yb,0)
  if dx<=1 and dy<=1 and xa<=xs.mean()<=xb and ya<=ys.mean()<=yb:mask|=cm
 if ref in precise_refs or b=='hero':
  # Exact isolated cells do not contain a neighbor. Keep substantial detached sprite pieces, including paired boots.
  for _,j,area,bw,bh in candidates:
   if area>=max(3,mask.sum()*.012):mask|=(lab==j)&fg
 holes=ndi.binary_fill_holes(mask)&~mask;mask|=holes&(dist>11)
 # restore 1 px dark outline connected to the silhouette, excluding uniform backdrop
 darkoutline=(lum<bg.mean()-7)&(dist>10)
 mask|=ndi.binary_dilation(mask,iterations=1)&darkoutline
 a[:,:,3]=mask.astype(np.uint8)*255;a[~mask,:3]=0;out=Image.fromarray(a);bb=out.getbbox();out=out.crop(bb) if bb else out;raw_cache[key]=out;return out.copy()
def fit(im,size,opaque=False):
 w,h=size
 if opaque:return im.convert('RGB').resize(size,Image.Resampling.BOX).convert('RGBA')
 im=im.convert('RGBA');bb=im.getbbox();im=im.crop(bb) if bb else im
 sc=min(w/im.width,h/im.height);nw,nh=max(1,round(im.width*sc)),max(1,round(im.height*sc)); out=Image.new('RGBA',(w,h))
 f=im.resize((nw,nh),Image.Resampling.BOX if sc<1 else N);a=np.array(f);a[:,:,3]=np.where(a[:,:,3]>=115,255,0);a[a[:,:,3]==0,:3]=0;f=Image.fromarray(a);out.alpha_composite(f,((w-nw)//2,(h-nh)//2));return out

def cut(ref,size=(16,16),opaque=False):return fit(raw_extract(ref,opaque),size,opaque)
def pixelize(im):
 a=np.array(im.convert('RGBA'));a[:,:,3]=np.where(a[:,:,3]>=128,255,0);a[a[:,:,3]==0,:3]=0;return Image.fromarray(a)
# Reuse the game's canonical family rules and tinting, but without 8-level color rounding.
exec(s[s.index("colors={'white'"):s.index('def save_asset(')])
# preserve improved pixelize (exec above defines colors/tint/hue only)
exec(s[s.index('def reftext('):s.index('# Primitive purpose-specific UI only;')].replace("row(tile_source,'initial_sprites','ice netherrack',[932,1084],590,65,68)","row(tile_source,'initial_sprites','ice netherrack',[932,1084],590,65,68)"))
# Correct false cube substitutes and use distinct material silhouettes.
# All direct texture crops should use square interiors; only flat terrain, not decorative objects.
rectmap(tile_source,'initial_sprites',{'ice':(899,562,948,625)})
# Full netherrack face is synthesized from the red cave material reference, not the lava icon.
tile_source['netherrack']=('environment',(862,1001,889,1030))
# Use actual front-face textures for logs and planks even on catalog icons; avoid labels.
# Missing v1.3 direct sources are reconstructed from their actual previously documented sources, not invented content IDs.
# Quality metadata and detailed source masters for direct isolated sprites.
M=A/'masters_2x';shutil.rmtree(M,ignore_errors=True);M.mkdir(parents=True,exist_ok=True)

def srcref(text):
 q=re.search(r'([a-z_]+):(-?\d+),(-?\d+),(-?\d+),(-?\d+)',text or '')
 if q and q[1] in I:return (q[1],tuple(map(int,q.groups()[1:])))
 return None

def extract_frames(text):
 return [(q[0],tuple(map(int,q[1:]))) for q in re.findall(r'([a-z_]+):(-?\d+),(-?\d+),(-?\d+),(-?\d+)',text or '') if q[0] in I]
# Direct and generated items are recreated before dependent graphics.
oldmeta={m['id']:dict(m) for m in manifest}; cleaned={}; master={}; methods=collections.Counter(); fallback=[]; unresolved=[]
def oldframes(m):
 im=Image.open(OLD/m['path']).convert('RGBA'); w,h=m['width'],m['height'];return [im.crop((i*w,0,(i+1)*w,h)) for i in range(m['frames'])]

def simple_clean(im,opaque=False):
 if opaque:return pixelize(im.convert('RGB').convert('RGBA'))
 a=np.array(im.convert('RGBA')); mask=a[:,:,3]>0; h,w=mask.shape
 # Existing authored UI and animation frames may include intended panel surfaces: do not erase them.
 a[~mask,:3]=0;return Image.fromarray(a)

def commit(m,fs,method,src,ms=None):
 w,h,n=m['width'],m['height'],m['frames'];out=Image.new('RGBA',(w*n,h));fs=[pixelize(f.resize((w,h),N)) for f in fs];
 for i in range(n):out.alpha_composite(fs[i%len(fs)],(i*w,0))
 path=P/m['path'];out.save(path,optimize=True);cleaned[m['id']]=fs[0];m.update(method=method,source=src,sha256=hashlib.sha256(path.read_bytes()).hexdigest(),status='technical_repair_review_required',alpha_mode='opaque_surface' if all(f.getchannel('A').getextrema()==(255,255) for f in fs) else 'transparent_sprite',image_width=out.width,image_height=out.height)
 methods[method]+=1
 if ms is not None and n==1:
  p=M/m['group']/(m['id'].split('.',1)[1]+'.png');p.parent.mkdir(parents=True,exist_ok=True);ms.save(p,optimize=True);m['master_path']=str(p.relative_to(P));m['master_width']=ms.width;m['master_height']=ms.height;master[m['id']]=ms

# Native art for flat surfaces and unique silhouettes. Color choices follow the reference families.
from PIL import ImageColor
natural_tints={'packed_dirt':'#8c5734','clay_rich_dirt':'#947264','meadow_moss_block':'#749c39','birch_leaves':'#789f36','bark':'#795034','knotty_log':'#825336','marble':'#c6c7d1','blue_clay_block':'#758dc4','light_moss':'#84bd49','packed_snow':'#d6eff4','blue_ice':'#89c8ed','sandstone':'#cfb37a','red_sandstone':'#ba6536','sea_gravel':'#778b8f','pearl_sand':'#ded3ad','dark_prismarine':'#34696b','sea_lantern':'#d3eadc','pink_moss':'#b96b98','cherry_bark':'#8b4e56','smooth_basalt':'#54545f','soul_sand':'#665044','decorative_magma_block':'#b74b22','crimson_stem':'#a64c65','sugar_cane':'#78ad44','wool':'#e8e4dc','meat_treat':'#ba493c','cooked_cod':'#c6a575','cooked_salmon':'#b47445','baked_potato':'#b99556','golden_carrot':'#e9b738','beetroot_soup':'#b94c49','dried_kelp':'#385f32','oak_window':'#a6d9e8','oak_step':'#b98a4f','birch_door':'#d5bb86','oak_beam':'#946338','oak_fence_gate':'#a57547','stone_pillar':'#99999f','stone_mosaic':'#8c8996','spruce_door':'#77502f','bamboo_fence':'#aab34d','bamboo_mat':'#c6c279','tropical_roof':'#aa8051','desert_mosaic':'#d2b37a','sandstone_pillar':'#d4ba85','ceramic_planter':'#ba6342','glass_tunnel':'#91cfdd','cherry_door':'#d78b9f','quartz_pillar':'#e3dfdc','crimson_gate':'#8e3d50'}
flower_tints={'poppy':'#e74b43','cornflower':'#4b83ce','red_tulip':'#db4848','white_tulip':'#e8e6e1','pink_tulip':'#d97aa9','oxeye_daisy':'#e8e4d6','sunflower':'#ecca43','lavender':'#9d74c2','orchid':'#73cbd8','cherry_blossom':'#f097bf','cactus_flower':'#eac56c','cocoa_flower':'#e4b16a','spore_blossom':'#d884b1'}
# Use a small native pixel drawing where no honest matching icon exists on the reference boards.
def native_special(id):
 im=Image.new('RGBA',(16,16));d=ImageDraw.Draw(im)
 if id=='string':
  d.line([(2,12),(4,7),(9,4),(12,5),(12,9),(7,12),(4,10),(7,7),(13,9)],fill='#e8dfce',width=2);d.line([(2,12),(4,7),(9,4)],fill='#fff5e0')
 elif id=='egg':d.ellipse((4,1,11,14),fill='#dfcbb1',outline='#9d856e');d.line((6,3,6,9),fill='#fff2dc',width=2)
 elif id in ['dripstone','stalactite','stalagmite']:
  # Isolated stone shape, no opaque frame. Tapered bands with darker outer side.
  pal=('#9b766d','#c3a095','#dfc0ae','#6e514e') if id=='dripstone' else ('#8c858e','#c1b6bc','#e2d7d1','#56515d')
  for y in range(14):
   yy=14-y if id=='stalagmite' else y+1; half=max(0,6-y//2);x0=7-half;x1=8+half
   d.rectangle((x0,yy,x1,yy),fill=pal[0]);d.point((x0,yy),fill=pal[3]);d.point((x0+1,yy),fill=pal[2]);d.point((x1,yy),fill=pal[3]);
   if x1-x0>4 and y%3==0:d.line((x0+2,yy,x1-1,yy),fill=pal[1])
 elif id=='polar_bear_spawn_egg':
  d.ellipse((3,1,12,15),fill='#b9d1e4',outline='#7694b0');d.line((5,4,5,11),fill='#effaff',width=2)
  for x,y in [(8,4),(10,7),(6,9),(9,12),(4,7)]:d.rectangle((x,y,x+1,y+1),fill='#7393ab')
 elif id=='cactus':
  d.polygon([(6,1),(10,1),(10,6),(13,6),(13,3),(15,3),(15,9),(10,9),(10,14),(6,14),(6,9),(1,9),(1,4),(3,4),(3,7),(6,7)],fill='#398e36',outline='#214f2b');d.line((7,2,7,12),fill='#85cd46');d.line((9,3,9,12),fill='#5cb94b');d.point((2,6),fill='#c7dc86')
 elif id=='fossilized_leaf':
  d.polygon([(2,12),(2,8),(5,4),(13,1),(14,7),(11,12),(6,14)],fill='#8b8172',outline='#554a3f');d.line([(2,14),(7,9),(12,3)],fill='#c4b8a0',width=2);d.line([(7,9),(5,5)],fill='#b4a78d');d.line([(8,8),(12,9)],fill='#b4a78d')
 elif id in ['old_coin','silver_button']:
  c='#d4a557' if id=='old_coin' else '#bfc6cc';d.ellipse((1,1,14,14),fill='#705033' if id=='old_coin' else '#626873');d.ellipse((2,2,13,13),fill=c);d.ellipse((4,4,11,11),outline='#a57643' if id=='old_coin' else '#889199');d.arc((2,2,13,13),180,290,fill='#f8e6b5',width=2)
  if id=='old_coin':d.rectangle((7,5,8,10),fill='#f5d992')
  else:
   for x,y in [(6,6),(9,6),(6,9),(9,9)]:d.point((x,y),fill='#464c55')
 elif id=='golden_crown':
  d.polygon([(1,4),(4,7),(5,2),(8,6),(10,2),(12,7),(15,4),(13,13),(3,13)],fill='#d59621',outline='#8a551c');d.line((3,11,13,11),fill='#fff08a',width=2);d.rectangle((7,7,9,9),fill='#c64c4d');d.point((8,7),fill='#ffd2aa')
 elif id in ['silver_star','crystal_star']:
  col='#c5d5e0' if id=='silver_star' else '#76e5ec';d.polygon([(8,0),(10,5),(15,6),(11,10),(12,15),(8,12),(3,15),(4,10),(0,6),(6,5)],fill=col,outline='#506e88');d.line([(8,2),(7,7),(3,7)],fill='#f5ffff',width=1)
 elif id=='glass_butterfly':
  d.polygon([(7,7),(1,2),(0,7),(3,11),(7,10),(7,7),(14,2),(15,7),(12,11),(8,10)],fill='#7ccbdc',outline='#427c9a');d.line((7,4,7,12),fill='#cbd5da',width=2);d.line((2,4,5,7),fill='#def9ff');d.line((13,4,10,7),fill='#def9ff')
 elif id=='snow_globe':
  d.ellipse((2,0,13,12),fill='#5fa4c0',outline='#c0d8dd');d.rectangle((3,12,12,15),fill='#805a3b');d.line((4,13,11,13),fill='#c99b56');d.polygon([(8,3),(5,9),(11,9)],fill='#e0f6f7');d.point((4,4),fill='#fff');d.point((11,3),fill='#fff')
 elif id=='ancient_tablet':
  d.polygon([(3,1),(12,1),(14,3),(14,14),(2,14),(2,3)],fill='#a6957b',outline='#695e4f');d.line((4,3,11,3),fill='#d5c2a0');
  for y in [5,8,11]:d.line((5,y,11,y),fill='#74604a',width=1)
 elif id=='wooden_talisman':
  d.polygon([(8,1),(12,4),(13,9),(8,15),(3,9),(4,4)],fill='#b1824d',outline='#68452e');d.ellipse((6,5,10,9),fill='#d9b677',outline='#8a603e');d.line((8,3,8,4),fill='#f5d492')
 elif id=='ancient_pine_cone':
  d.polygon([(7,1),(10,2),(13,6),(13,11),(9,15),(5,14),(2,10),(3,5)],fill='#805534',outline='#483527');
  for y in range(3,14,3):d.line((4,y,11,y+1),fill='#bf8e52',width=2)
 elif id=='golden_scarab':
  d.ellipse((3,3,12,14),fill='#c58a27',outline='#77531d');d.line((7,4,7,13),fill='#fff09a',width=2);d.ellipse((5,0,10,4),fill='#e3ba4f');
  for y in [5,9,12]:d.line((0,y,4,y+1),fill='#a57627');d.line((11,y+1,15,y),fill='#a57627')
 elif id=='bottled_map':
  d.polygon([(6,1),(10,1),(10,4),(13,6),(13,13),(11,15),(4,15),(2,13),(2,6),(6,4)],fill='#6fa5ae',outline='#b9e0dc');d.rectangle((6,0,10,2),fill='#b08144');d.rectangle((5,6,10,12),fill='#d8c895');d.line((6,7,9,10),fill='#62946b');d.point((9,8),fill='#d64e42')
 elif id=='quartz_watch':
  d.rectangle((6,0,9,15),fill='#ad9f8c');d.ellipse((2,3,13,13),fill='#d5cbba',outline='#79746b');d.line((7,8,7,5),fill='#514a44',width=1);d.line((7,8,10,8),fill='#514a44',width=1);d.point((5,5),fill='#fff8e6')
 elif id=='jade_figurine' or id=='obsidian_figurine':
  col='#4da67c' if id=='jade_figurine' else '#594475';hi='#8edab5' if id=='jade_figurine' else '#977dc2';d.rectangle((4,2,11,7),fill=col);d.rectangle((3,7,12,12),fill=col);d.rectangle((2,13,13,15),fill=col);d.line((4,2,10,2),fill=hi);d.point((6,4),fill=hi);d.point((9,4),fill=hi);d.line((4,8,4,11),fill=hi)
 else:return None
 return im

def flat_material(id):
 if id=='wool' or id.endswith('_wool'):
  col=next((v for k,v in sorted(colors.items(),key=lambda z:-len(z[0])) if id.startswith(k+'_')),'#dddce1');r,g,b=ImageColor.getrgb(col);a=np.zeros((16,16,4),np.uint8);seed=int(hashlib.sha256(id.encode()).hexdigest()[:8],16);rng=random.Random(seed)
  for yy in range(16):
   for xx in range(16):
    n=rng.choice([-12,-8,-4,0,4,8,12])+ (4 if (xx+yy)%4==0 else 0);a[yy,xx]=[max(0,min(255,c+n)) for c in (r,g,b)]+[255]
  return Image.fromarray(a)
 if id in ['emerald_block','diamond_block','gold_block','netherite_block']:
  pal={'emerald_block':('#146746','#259b61','#57d893','#a5efd0'),'diamond_block':('#20798c','#2ca9c0','#6de9e9','#bdfcff'),'gold_block':('#9f681c','#d49c25','#f6d54d','#fff3aa'),'netherite_block':('#362b43','#55445e','#80658c','#ad91bc')}[id];im=Image.new('RGBA',(16,16),pal[1]);d=ImageDraw.Draw(im);d.rectangle((0,0,15,15),outline=pal[0]);d.line((1,1,14,1),fill=pal[3]);d.line((1,1,1,14),fill=pal[2]);d.line((14,2,14,14),fill=pal[0]);d.line((2,14,14,14),fill=pal[0]);d.rectangle((4,4,11,11),outline=pal[2]);d.line((4,4,11,4),fill=pal[3]);return im
 if id=='bamboo_block':
  im=Image.new('RGBA',(16,16),'#a2ad55');d=ImageDraw.Draw(im)
  for x in [0,4,8,12]:d.rectangle((x,0,x+3,15),fill='#859c42');d.line((x+1,0,x+1,15),fill='#cbd27a');d.line((x+3,0,x+3,15),fill='#5b7335')
  for y in [4,11]:d.line((0,y,15,y),fill='#d9d38c')
  return im
 return None

def getitem(id,tile=False):
 f=flat_material(id)
 if f is not None:return f,'authored_native_texture','native texture based on approved material palette'
 f=native_special(id)
 if f is not None:return f,'authored_pixel_repair','custom native pixel silhouette'
 # Recolor the correct family instead of choosing arbitrary random pastel hues.
 if id in natural_tints and id not in source and id not in tile_source:
  base=family(id)
  if base and base!=id:
   im,_,src=item_sprite(base,tile)
   if im:return tint(im,natural_tints[id],.70),'family_derivative',base+'; '+src
 if id in flower_tints and id not in source:
  im,_,src=item_sprite('flower');
  if im:return tint(im,flower_tints[id],.90,lambda a:(a[:,:,0].astype(int)>a[:,:,1].astype(int)-20)&(a[:,:,:3].mean(2)>110)),'family_derivative','flower; '+src
 return item_sprite(id,tile)
# first pass
for m in manifest:
 g=m['group'];id=m['id'].split('.',1)[1];w,h,n=m['width'],m['height'],m['frames'];
 if g not in ['items','tiles','digit_skins']:continue
 if g=='digit_skins': key={'wood':'oak_planks','iron':'iron_ingot','gold':'gold_ingot','crystal':'rock_crystal','cherry':'cherry_planks'}.get(id,id)
 else:key=id
 im,method,src=getitem(key,g in ['tiles','digit_skins']);
 if im is None:
  # preserve valid prior native drawing, report if its reference was not reconstructed
  fs=oldframes(m);fallback.append(m['id']);commit(m,fs,'retained_native_review',m['source']);continue
 # Recover true 2x masters for direct source crops; never call an upscale a detailed master.
 rf=srcref(src);ms=None
 if rf and method=='reference_crop':
  opaque=(rf in tile_source.values() and key not in ['vines','lily_pad','stalactite','stalagmite','seagrass_block','kelp_block','coral_block'])
  ms=fit(raw_extract(rf,opaque),(w*2,h*2),opaque)
 commit(m,[im],method+'_cleaned',src,ms)
print('item/tiles',len(cleaned),'fallback',len(fallback),flush=True)
# remaining code below
# Additional animation, UI and scene assets. For native animations, preserve the original manifest frame count.
# Direct hero animations use the cleaned actual frame regions, not the previously shrunken PNG.
exec(s[s.index('# Character animations: exact row frames'):s.index('# generate all small assets')]) if False else None
orig=(OLD/'tools/build_working_pack.py').read_text();exec(orig[orig.index('def ui_draw('):orig.index('# Original logo')]);exec(orig[orig.index('hero_rows={'):orig.index('# generate all small assets')]);
# Bound the motion frame vertically to its own art row; avoid horizontal separator and label lines.
hero_rows={k:(side,y) for k,(side,y) in hero_rows.items()}
def hero_frame(id,n,w,h):
 if id in hero_rows:
  side,y=hero_rows[id]; xs=[219,305,393,480] if side=='left' else [795,894,990,1080]; x=xs[n%4];ref=('hero',(x-38,y-29,x+38,y+29));return cut(ref,(w,h)),reftext(ref)
 if id in hero_sources:return cut(hero_sources[id],(w,h)),reftext(hero_sources[id])
 base={'hold_axe':'hold_pickaxe','eat':'feed_pet','sleep':'idle','pet_stroke':'feed_pet','place_block':'mine_hit_1','cast_rod':'hold_fishing_rod','reel_rod':'hold_fishing_rod','tilt_mine':'mine_hit_2','return_home':'walk','side_left':'side_left','side_right':'side_right'}.get(id,'idle');return hero_frame(base,n,w,h)
# Transparent sprite offsets preserve a one-pixel safe animation margin and never add stray marker pixels.
def animate(base,n,kind):
 w,h=base.size; result=[]
 if n==1:return [base]
 # breathing/stepping: preserve the entire sprite. Move only within transparent frame margins.
 bb=base.getbbox();bw,bh=(bb[2]-bb[0],bb[3]-bb[1]) if bb else (w,h)
 if kind in ['walk','react','jump','hover','swim','roll','slow','idle','motion','outfit']:
  src=base.crop(bb) if bb else base
  sc=min((w-2)/src.width,(h-2)/src.height,1.0);sz=(max(1,round(src.width*sc)),max(1,round(src.height*sc)));src=src.resize(sz,N)
  for i in range(n):
   t=[0,1,0,-1][i%4]; f=Image.new('RGBA',(w,h));xx=(w-src.width)//2;yy=(h-src.height)//2
   if kind in ['swim','walk','roll']:xx+=t
   else:yy+=t
   f.alpha_composite(src,(xx,yy));result.append(f)
 else:
  for i in range(n):
   f=ImageEnhance.Brightness(base).enhance([1,1.14,.91,1.06][i%4]);result.append(f)
 return result
# Rebuild UI pieces at their own native grid rather than sampling printed captions.
def clean_ui(id,w,h):
 im=Image.new('RGBA',(w,h));d=ImageDraw.Draw(im)
 if id in ['heart_full','heart_half','heart_empty']:
  pts=[(0,4),(2,2),(5,2),(7,4),(9,2),(12,2),(15,5),(15,8),(8,15),(0,8)];d.polygon(pts,fill='#dd3e4d' if id!='heart_empty' else '#292536',outline='#6d2939' if id!='heart_empty' else '#b7a9bf');
  if id=='heart_half':d.rectangle((8,2,15,15),fill=(0,0,0,0));d.line([(8,4),(10,2),(12,2),(15,5),(15,8),(8,15)],fill='#b7a9bf',width=1)
  if id!='heart_empty':d.line((2,4,5,4),fill='#ffb0ac',width=2);d.line((2,6,2,7),fill='#ffb0ac')
  return im
 if id in ['slot_empty','slot_active','slot_locked'] or id.startswith(('button_','tab_','panel_')) or id=='panel':
  fill='#272331';outline='#c7b9d1' if id!='slot_active' else '#f7cb52';
  if 'pressed' in id:fill='#473a61'
  elif 'disabled' in id:fill='#45404d'
  elif 'primary' in id or 'selected' in id:fill='#6249a0'
  elif 'confirm' in id or 'play' in id:fill='#4c9635'
  elif 'cancel' in id:fill='#a43e49'
  d.polygon([(2,0),(w-3,0),(w-1,2),(w-1,h-3),(w-3,h-1),(2,h-1),(0,h-3),(0,2)],fill=fill,outline=outline);d.line((2,1,w-3,1),fill='#e5d7ee' if id!='slot_active' else '#ffe6a1');d.line((2,h-2,w-3,h-2),fill='#171420');d.line((1,3,1,h-4),fill='#72677e');
  if id=='slot_locked':d.rectangle((5,7,10,12),fill='#9e95b2',outline='#e2d9ec');d.arc((5,3,10,10),180,360,fill='#e2d9ec',width=1)
  return im
 if id=='cart':
  d.polygon([(1,4),(14,4),(13,10),(11,11),(4,11),(2,10)],fill='#8c8a9b',outline='#484654');d.rectangle((1,3,14,4),fill='#d0cbd9');d.line((3,6,12,6),fill='#b3aebd');d.rectangle((4,11,6,13),fill='#34323f');d.rectangle((10,11,12,13),fill='#34323f');d.point((5,12),fill='#a8a2b6');d.point((11,12),fill='#a8a2b6');return im
 if id in ['crack_1','crack_2','crack_3']:
  # A genuinely transparent overlay, not a second stone texture baked behind cracks.
  segments=[[(8,0),(6,4),(9,7),(6,10),(7,15)],[(9,7),(14,5),(15,3)],[(6,10),(2,8),(0,10)],[(6,4),(2,2),(0,3)],[(9,7),(13,11),(15,13)],[(7,15),(11,13),(14,15)]]
  for path in segments[:[1,3,6][int(id[-1])-1]]:d.line(path,fill='#302b39',width=1)
  return im
 if id=='logo':
  # The accepted wordmark, not the sky or house behind it. This file is a brand mark, not localized UI text.
  ref=R/'image(20261211-001544).webp'
  if ref.exists():
   img=Image.open(ref).convert('RGBA');arr=np.array(img.crop((85,145,430,230)));rgb=arr[:,:,:3].astype(int);r,g,b=rgb[:,:,0],rgb[:,:,1],rgb[:,:,2];keep=~((b>r+15)&(g>r+13));lab,nc=ndi.label(keep,np.ones((3,3)));counts=np.bincount(lab.ravel());counts[0]=0;keep=lab==np.argmax(counts);arr[:,:,3]=keep.astype(np.uint8)*255;arr[~keep,:3]=0;return fit(Image.fromarray(arr),(w,h))
 if id=='sun':d.ellipse((3,3,12,12),fill='#f8d76c');d.rectangle((5,5,10,10),fill='#fff5a9');
 elif id=='moon':d.ellipse((2,1,13,14),fill='#e9e9cf');d.ellipse((7,0,15,10),fill=(0,0,0,0));
 elif id=='torch':return cleaned.get('item.torch').resize((w,h),N)
 else:return None
 return im
# Actual multi-frame sequences from the approved FX reference board (not artificial frame hash variation).
fx_sequences={'chest_open':([333,386,438,490],(710,750)),'trophy_pop':([554,600,646,692],(711,750)),'torch_flicker':([749,796,843,891],(703,751)),'chicken_peck':([331,384,437,487],(783,820)),'fish_swim':([568,665],(783,820)),'bee_hover':([766,861],(783,820)),'minecart_jump':([946,998,1050,1101],(787,821)),'sparkle':([330,369,407,447],(880,909)),'dust':([505,541,579,617],(880,909)),'glow':([662,700,738,774],(880,909))}
# `loot_popup` contains language-dependent text in the board; use the actual resource sprite and runtime UI text instead.
# Clean source frames for a full sprite group; direct source shape first, palette variants from item counterpart.
for m in manifest:
 if m['id'] in cleaned:continue
 g=m['group'];id=m['id'].split('.',1)[1];w,h,n=m['width'],m['height'],m['frames'];rf=srcref(m.get('source')); fs=[];ms=None;method='native_art_normalized';src=m['source']
 if g=='pets':
  pet,anim=id.rsplit('_',1);base=cleaned.get('item.'+pet)
  if base is None:base,_,_=pet_sprite(pet)
  fs=animate(base,n,'react' if anim=='react' else 'idle');method='cleaned_pet_motion_draft';src=manifests.get('item.'+pet,{}).get('source',src)
  mm=master.get('item.'+pet)
  if mm is not None:ms=mm
 elif g=='hero':
  fs=[];refs=[]
  for i in range(n):f,rs=hero_frame(id,i,w,h);fs.append(f);refs.append(rs)
  src='; '.join(refs);method='cleaned_reference_sequence' if id in hero_rows or id in hero_sources else 'cleaned_motion_derivative';rf=srcref(refs[0]);ms=fit(raw_extract(rf),(w*2,h*2)) if rf else None
 elif g=='faces':
  if id in hero_sources:rf=hero_sources[id]
  if rf:fs=[cut(rf,(w,h))];ms=fit(raw_extract(rf),(w*2,h*2));src=reftext(rf);method='cleaned_reference_crop'
 elif g=='outfits':
  outfit,anim=id.rsplit('_',1) if '_' in id else (id,'idle');baseid=outfit if outfit in hero_sources else id if id in hero_sources else None
  if baseid:rf=hero_sources[baseid]
  if rf:
   base=cut(rf,(w,h));ms=fit(raw_extract(rf),(w*2,h*2));
   if outfit in ['wood_armor','stone_armor']:base=tint(base,'#a46c39' if outfit=='wood_armor' else '#777984')
   fs=animate(base,n,anim if anim in ['walk','idle','jump'] else 'motion')
   if n>1 and anim in ['walk','mine','hold']:
    fs=[]
    for i in range(n):
     frame=base.copy();a=np.array(frame);leg_y=max(1,int(h*.72));
     if anim=='walk':
      left=Image.fromarray(a[leg_y:,:w//2].copy());right=Image.fromarray(a[leg_y:,w//2:].copy());a[leg_y:]=0;frame=Image.fromarray(a);shift=[0,-1,0,1][i%4];frame.alpha_composite(left,(shift,leg_y-(1 if shift<0 else 0)));frame.alpha_composite(right,(w//2-shift,leg_y-(1 if shift>0 else 0)))
     elif anim=='mine':
      tool=cleaned['item.iron_pickaxe'].resize((9,9),N).rotate([0,40,-30,0][i%4],N);frame.alpha_composite(tool,(w-9,[10,6,13,10][i%4]))
     else:frame.alpha_composite(cleaned['item.iron_pickaxe'].resize((8,8),N),(w-8,h//2))
     fs.append(frame)
   method='cleaned_outfit_motion_draft' if n>1 else 'cleaned_reference_crop';src=reftext(rf)
 elif g=='mobs':
  mob,anim=id.rsplit('_',1);centers={'creeper':54,'zombie':144,'skeleton':225,'enderman':301,'spider':400,'slime':512};rf=('initial_sprites',(centers.get(mob,876)-40,265,centers.get(mob,876)+40,356)) if mob!='villager' else None
  if mob=='villager':
   # Villager portrait is not a framed menu button. Isolate the head/body from the actual offline shop reference.
   rf=('extended',(110,205,158,264))
  if rf:base=cut(rf,(w,h));fs=animate(base,n,anim);ms=fit(raw_extract(rf),(w*2,h*2));method='cleaned_mob_motion_draft' if n>1 else 'cleaned_reference_crop';src=reftext(rf)
 elif g in ['trophies','achievements']:
  # Existing individually identified award motifs are retained, but all base trophies are re-extracted cleanly.
  if rf:
   base=cut(rf,(w,h));d=ImageDraw.Draw(base);d.rectangle((6,4,9,7),fill=hue_for(id));fs=[base];method='cleaned_trophy_family_derivative';src=reftext(rf)+'; '+id
 elif g in ['biomes','scenes','biome_badges']:
  b=id if g=='biome_badges' else id.rsplit('_',1)[0];night=id.endswith('_night'); x,y=biome_xy.get(b,(77,946));
  # Interior of the approved scene preview, excluding colored title badges, caption and bottom swatch rows.
  xx1,xx2=(x-52,x+52);scene=I['environment'].crop((int(xx1),898,int(xx2),994)).convert('RGBA')
  if night:scene=ImageEnhance.Brightness(scene).enhance(.58)
  if g=='biomes':
   out=Image.new('RGBA',(w,h),'#26334f' if night else '#68bde7');out.alpha_composite(scene.resize((w,195),N),(0,175));d=ImageDraw.Draw(out)
   for j in range(7):
    xx=(j*67+19)%w;yy=30+(j*29)%130;d.rectangle((xx,yy,xx+(2 if night else 20),yy+(2 if night else 6)),fill='#d9e8fc' if night else '#d3ecf2')
   ground={'snow':'snow','desert':'sand','nether':'netherrack','end':'end_stone','ocean':'sand','mine':'stone','lush':'moss_block'}.get(b,'grass_block')
   for yy in range(370,h,24):
    for xx in range(0,w,24):out.alpha_composite(cleaned.get('tile.'+(ground if yy==370 else 'stone' if b in ['mine','nether','end'] else 'dirt'),cleaned['tile.stone']).resize((24,24),N),(xx,yy))
   fs=[out];method='recomposed_reference_scene'
  else:fs=[scene.resize((w,h),N)];method='cleaned_scene_crop'
  src=f'environment:{xx1},898,{xx2},994; interior scene only'
 elif g=='autotiles':
  base=id.split('_')[0];key={'grass':'grass_block','path':'path_block','moss':'moss_block'}.get(base,base);f=cleaned.get('tile.'+key)
  if f is not None:
   f=f.copy();kind=id[len(base)+1:];d=ImageDraw.Draw(f);c='#775138' if base=='grass' else '#191d2d'
   if kind!='center':d.rectangle((0,0,2,15),fill=c)
   if kind in ['corner','t_junction','cross','inner_corner']:d.rectangle((0,0,15,2),fill=c)
   if kind in ['t_junction','cross']:d.rectangle((13,0,15,15),fill=c)
   fs=[f];method='recomposed_autotile_draft'
 elif g in ['ui','fx','academy'] and rf and m['method'] not in ['authored_ui_pixel_draft','authored_pixel_mask']:
  # Reuse canonical corrected icon where source is the same. Keep UI control backgrounds only for actual panels/slots.
  matches=[k for k in cleaned if k.startswith('item.') and srcref(manifests[k].get('source'))==rf and manifests[k]['method']=='reference_crop_cleaned']
  if id in ui_sources:rf=ui_sources[id]
  # Actual emerald icon / canonical resource consistency
  if id=='emerald':rf=source['emerald']
  if id in ['chest_open','chest_closed','cart','crack_1','crack_2','crack_3']:
   rf=ui_sources.get(id,rf)
  base=cleaned[matches[0]].resize((w,h),N) if matches else cut(rf,(w,h));fs=animate(base,n,'motion' if g=='fx' else 'idle') if n>1 else [base];ms=fit(raw_extract(rf),(w*2,h*2)) if not matches else master.get(matches[0]);method='cleaned_reference_motion_draft' if n>1 else 'cleaned_reference_crop';src=reftext(rf)
 if g in ['ui','fx','academy']:
  if n==1:
   custom=clean_ui(id,w,h)
   if custom is not None:fs=[custom];ms=None;method='authored_native_ui_repair';src='native transparent UI component'
  elif id in fx_sequences:
   xs,yr=fx_sequences[id];fs=[];rr=[]
   for j in range(n):
    x=xs[j%len(xs)];ref=('ui',(x-20,yr[0],x+20,yr[1]));precise_refs.add(ref);fs.append(cut(ref,(w,h)));rr.append(reftext(ref))
   method='cleaned_reference_sequence';src='; '.join(rr);ms=None
  elif id in ['cart_roll','cart_slow']:
   fs=animate(clean_ui('cart',w,h),n,'roll');method='authored_native_motion_draft';src='native minecart with motion offsets';ms=None
  elif id=='block_break':
   fs=[clean_ui('crack_'+str(1+min(2,j)),w,h) for j in range(n)];method='authored_native_overlay_sequence';src='transparent crack overlays';ms=None
  elif id in ['heart_pop']:
   fs=animate(clean_ui('heart_full',w,h),n,'motion');method='authored_native_motion_draft';src='native heart motion';ms=None
  elif id in ['seed_reward','pet_feed','seed_scatter']:
   fs=animate(cleaned['item.wheat_seeds'].resize((w,h),N),n,'motion');method='cleaned_resource_motion';src='canonical seeds';ms=None
 if not fs:
  fs=[simple_clean(f) for f in oldframes(m)];method='native_art_normalized';src=m['source']
 # preserve non-static motion strips without inventing unattached sparkle pixels; mark as draft.
 if n>1 and len({f.tobytes() for f in fs})<2:fs=animate(fs[0],n,'motion');method+='_motion_draft'
 commit(m,fs,method,src,ms)
print('all assets',len(cleaned),'masters',len(master), 'weak',dict(cut_stats),flush=True)
# Rebuild previews from the same corrected assets, optionally using genuine detailed masters at larger on-screen sizes.
layouts=json.loads((C/'screen_layouts.json').read_text()); screens=json.loads((C/'screens_manifest.json').read_text());fonts={}
def font(n,b=True):
 key=(n,b)
 if key not in fonts:fonts[key]=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSansCondensed'+('-Bold' if b else '')+'.ttf',n)
 return fonts[key]
for rec in screens:
 for st,layout in layouts[rec['id']].items():
  im=Image.new('RGBA',(212,520),'#1c1c2a');d=ImageDraw.Draw(im)
  for node in layout['nodes']:
   t=node['type']
   if t=='rect':d.rounded_rectangle(node['box'],radius=node.get('radius',4),fill=node.get('fill'),outline=node.get('outline'),width=1)
   elif t=='text':d.text((node['x'],node['y']),node['example'],font=font(node['size'],node.get('bold',True)),fill=node['color'],anchor='mt' if node['align']=='center' else 'lt')
   elif t=='sprite':
    aid=node['asset']; a=cleaned.get(aid)
    if a is None:continue
    w,h=node['w'],node['h']; hi=master.get(aid)
    if hi is not None and (w>=hi.width or h>=hi.height):a=hi
    # Keep aspect ratio of sprite canvas; original layout definitions remain authoritative.
    a=a.resize((w,h),N);im.alpha_composite(a,(node['x'],node['y']))
  path=P/layout['preview'];im.save(path,optimize=True)
  # exact default-state alias from previous file hash, otherwise first state
  olddefault=OLD/rec['production_layout']; oldstate=OLD/layout['preview']
  if olddefault.exists() and olddefault.read_bytes()==oldstate.read_bytes():shutil.copy2(path,P/rec['production_layout'])
print('screens rebuilt',flush=True)
# Atlas page reconstruction; exact RGBA byte comparison between atlas regions and standalone PNGs.
AT=A/'atlases';shutil.rmtree(AT);AT.mkdir();atlas_index={}
for group,rows in itertools.groupby(sorted(manifest,key=lambda x:(x['group'],x['id'])),key=lambda x:x['group']):
 if group=='biomes':continue
 page=0;x=y=1;line=0;atlas=Image.new('RGBA',(512,512));dirty=False
 def flush():
  if dirty:atlas.save(AT/f'{group}_{page:02}.png',optimize=True)
 for m in rows:
  im=Image.open(P/m['path']).convert('RGBA');w,h=im.size
  if x+w+1>512:x=1;y+=line+2;line=0
  if y+h+1>512:flush();page+=1;atlas=Image.new('RGBA',(512,512));x=y=1;line=0;dirty=False
  atlas.paste(im,(x,y));dirty=True;atlas_index[m['id']]={'file':f'art/production/atlases/{group}_{page:02}.png','rect':[x,y,w,h],'frames':[[x+i*m['width'],y,m['width'],m['height']] for i in range(m['frames'])]};x+=w+2;line=max(line,h)
 flush()
def dump(p,data):p.write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n')
def csv_out(p,rows):
 cols=list(dict.fromkeys(k for r in rows for k in r));
 with p.open('w',newline='',encoding='utf-8') as f:
  wr=csv.DictWriter(f,fieldnames=cols);wr.writeheader();wr.writerows({k:json.dumps(v,ensure_ascii=False) if isinstance(v,(list,dict)) else v for k,v in r.items()} for r in rows)
dump(C/'assets_manifest.json',manifest);csv_out(C/'assets_manifest.csv',manifest);dump(C/'atlas_index.json',atlas_index)
# Audit each frame, transparencies, border contamination candidates, native-size coverage, atlas integrity.
issues=[];missing=[];dim=[];blank=[];same=[];opaque_icons=[];small=[];edges=[];bad_atlas=[];hashbad=[];transparent_count=0;opaque_count=0;repaired_count=0;details=[]
for m in manifest:
 p=P/m['path'];aid=m['id'];w,h,n=m['width'],m['height'],m['frames'];g=m['group'];
 if not p.exists():missing.append(aid);continue
 im=Image.open(p).convert('RGBA');
 if im.size!=(w*n,h):dim.append(aid)
 if hashlib.sha256(p.read_bytes()).hexdigest()!=m['sha256']:hashbad.append(aid)
 if p.read_bytes()!=(OLD/m['path']).read_bytes():repaired_count+=1
 if m['alpha_mode']=='transparent_sprite':transparent_count+=1
 else:opaque_count+=1
 fs=[im.crop((i*w,0,(i+1)*w,h)) for i in range(n)];
 if n>1 and len({f.tobytes() for f in fs})<2:same.append(aid)
 bb=fs[0].getbbox();area=np.array(fs[0])[:,:,3]>0
 if not bb:blank.append(aid)
 ratio=(max((bb[2]-bb[0])/w,(bb[3]-bb[1])/h) if bb else 0)
 if g in ['items','pets','hero','faces','mobs','outfits']:
  if ratio<.65:small.append(aid)
  if area.all() and g in ['pets','hero','faces','mobs','outfits']:opaque_icons.append(aid)
  if g=='items' and area.all() and items.get(m.get('catalog_id'),{}).get('kind') in ['pet','egg','tool','food','gem','treasure']:opaque_icons.append(aid)
  # Heuristic: detached, almost full-width or full-height strokes at the border.
  if not area.all():
   for axis in (0,1):
    a=area if axis==0 else area.T
    if (a[0].sum()>=a.shape[1]*.75 and a[1].sum()<=a.shape[1]*.3) or (a[-1].sum()>=a.shape[1]*.75 and a[-2].sum()<=a.shape[1]*.3):edges.append(aid);break
 if aid in atlas_index:
  a=atlas_index[aid];xx,yy,ww,hh=a['rect']; atlas=Image.open(P/a['file']).convert('RGBA')
  if atlas.crop((xx,yy,xx+ww,yy+hh)).tobytes()!=im.tobytes():bad_atlas.append(aid)
 details.append(dict(id=aid,group=g,method=m['method'],alpha_mode=m['alpha_mode'],bounding_box=bb,coverage=round(float(area.mean()),3),largest_dimension_ratio=round(ratio,3),master_path=m.get('master_path',''),art_review='required'))
report=json.loads((OLD/'validation.json').read_text());report.update(release='1.4',asset_entries=len(manifest),changed_png_files=repaired_count,transparent_sprite_files=transparent_count,opaque_surface_files=opaque_count,detailed_master_files=len(master),missing_files=missing,wrong_dimensions=dim,blank_files=blank,invalid_hashes=hashbad,atlas_mismatches=bad_atlas,static_animation_strips=same,static_animation_strip_count=len(same),possible_edge_artifacts=sorted(set(edges)),undersized_silhouette_candidates=small,opaque_character_or_item_candidates=opaque_icons,retained_prior_native_assets=fallback,weak_source_segmentations=dict(cut_stats),visual_quality_approved=False,device_tested=False,method_counts=dict(methods),atlas_pages=len(list(AT.glob('*.png'))));report['semantic_review_required_count']=sum('derivative' in m['method'] or 'draft' in m['method'] for m in manifest);report['structural_validation_passed']=not any([missing,dim,blank,hashbad,bad_atlas]);dump(P/'validation.json',report);csv_out(C/'pixel_qa.csv',details)
review=[{'id':m['id'],'method':m['method'],'path':m['path'],'source':m['source'],'review_required':True,'priority':'inspect_edge' if m['id'] in edges else 'inspect_opacity' if m['id'] in opaque_icons else 'inspect_scale' if m['id'] in small else 'animation' if m['frames']>1 else 'visual_check'} for m in manifest];csv_out(C/'art_review_queue.csv',review)
# Gallery shows checkerboard instead of disguising transparency with a dark backdrop. Include higher-detail masters.
G=P/'gallery.html';html=G.read_text();html=html.replace('TimeCraft 1.3','TimeCraft 1.4').replace('Working pack 1.3','Repair build 1.4').replace('background:#191924','background:repeating-conic-gradient(#4b4b55 0% 25%,#292933 0% 50%) 0 0/16px 16px');
html=re.sub(r'const assets=.*?;const screens=',lambda _: 'const assets='+json.dumps(manifest,ensure_ascii=False)+';const screens=',html,count=1,flags=re.S);html=html.replace("e.append(img,link,sm);frag.append(e)","e.append(img,link,sm);if(a.master_path){let ml=document.createElement('a');ml.href=a.master_path;ml.textContent='2× source sample';e.append(ml)}frag.append(e)");G.write_text(html)
# Keep documentation English and record exactly what was done; no claim that automatic extraction is hand-drawn art.
(P/'docs/ASSET_REPAIR_1_4.md').write_text('''# TimeCraft 1.4 — Asset repair

The 1.3 extraction pipeline mixed labels, rules and background pixels with real sprite art before downsampling. This repair returns to the full-resolution reference boards, uses explicit source regions, isolates the main foreground component, removes edge rules, crops to the true silhouette, fits the available canvas and preserves RGBA alpha. The unlabeled original sprite atlas is preferred for key tools, animals, food and resources. Terrain and scene surfaces may intentionally remain opaque. Individual 16×16 and 16×24 runtime assets keep the existing IDs and geometry. Larger source-derived samples are stored in `art/production/masters_2x` where the source supports them; these are sampled independently from the reference images, not upscaled native PNGs; effective resolution varies by source. Preview screens and atlases are rebuilt from repaired resources. The checkerboard gallery makes alpha visible.

This is a technical repair, not full manual pixel-art approval. Some original reference shapes are themselves inconsistent, several unique catalog items were represented by family-derived sprites, and motion drafts remain approximations. Automated segmentation cannot certify semantic correctness or reconstruct absent pixels. Remaining candidates are listed in `content/pixel_qa.csv` and `content/art_review_queue.csv`. Do not treat structural validation as a guarantee of artistic quality. No firmware testing has been done. All original game content, reference boards, localizations and ID bindings remain intact.
''')
(P/'README.md').write_text(f'''# TimeCraft 1.4 — Repaired Asset Working Pack\n\nOpen `gallery.html` to inspect native PNGs over a checkerboard, 2× source samples and native-sized screen previews. All technical IDs and directories remain English. Existing game design, catalog, approved artwork references and localizations are preserved.\n\nAssets: {len(manifest)} | Changed PNGs: {repaired_count} | Larger source samples: {len(master)} | Screen previews: {len(screens)}\n\nRead `docs/ASSET_REPAIR_1_4.md` and `validation.json`. Technical cleanup is not final artistic approval. The review queue preserves visual and animation checks. No device tests have been performed.\n''')
shutil.copy2(Path(__file__),P/'tools'/'repair_assets.py')
# Update overview and before/after comparison on checkerboard.
sel=['watch_day','watch_night','hub','mine_hybrid','inventory','craft','friends','build','market_buy','steps','academy','cooldown'];ov=Image.new('RGB',(6*146,2*385),'#171723');dr=ImageDraw.Draw(ov)
for i,id in enumerate(sel):
 im=Image.open(A/'screens'/f'{id}.png').convert('RGB').resize((130,319),N);x=i%6*146+8;y=i//6*385+12;ov.paste(im,(x,y));dr.text((x,y+328),id,font=font(11),fill='white')
ov.save(P/'screen_overview.png')
keys=['item.netherite_shovel','item.shears','item.fishing_rod','item.llama_gray','item.diamond','ui.emerald','item.chicken_white','item.wolf_gray','item.stone','item.cherry_planks','item.ancient_debris','item.tropical_fish_treat'];comp=Image.new('RGB',(6*164,2*232),'#252332');dd=ImageDraw.Draw(comp)
for i,k in enumerate(keys):
 m=manifests[k]; x=i%6*164;y=i//6*232;dd.text((x+4,y+3),k.split('.',1)[1],font=font(12),fill='white')
 for j,root in enumerate([OLD,P]):
  px=x+37;py=y+20+j*100
  for yy in range(0,96,12):
   for xx in range(0,96,12):dd.rectangle((px+xx,py+yy,px+xx+11,py+yy+11),fill='#585865' if (xx//12+yy//12)%2 else '#353541')
  f=Image.open(root/m['path']).convert('RGBA').resize((96,96),N);comp.paste(f,(px,py),f);dd.text((x+3,py+37),'1.3' if j==0 else '1.4',font=font(11),fill='white')
comp.save(P/'asset_comparison.png');comp.save(R/'TimeCraft_asset_comparison_v1.4.png')
out=R/'TimeCraft_Repaired_v1.4.zip'
with zipfile.ZipFile(out,'w',zipfile.ZIP_DEFLATED,compresslevel=5) as z:
 for p in sorted(P.rglob('*')):
  if p.is_file():z.write(p,p.relative_to(P))
with zipfile.ZipFile(out) as z:assert z.testzip() is None
print('DONE',out.stat().st_size, {k:report[k] for k in ['changed_png_files','transparent_sprite_files','opaque_surface_files','detailed_master_files','static_animation_strip_count','structural_validation_passed']},'candidates',len(edges),len(opaque_icons),len(small),flush=True)
