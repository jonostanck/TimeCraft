from pathlib import Path
from PIL import Image,ImageDraw,ImageFont,ImageEnhance
import numpy as np, json,csv,shutil,hashlib,collections,colorsys,re,math,zipfile,random
R=Path('/mnt/data'); P=R/'TimeCraft_v1.3'; shutil.copytree(R/'TimeCraft_v1.2',P,dirs_exist_ok=True)
A=P/'art/production'; C=P/'content'; B=P/'art/reference/production_boards'; B.mkdir(parents=True,exist_ok=True)
boards={'environment':'a_highly_detailed_pixel_art_infographic_in_the_sa.png','items':'a_richly_detailed_pixel_art_infographic_in_the.png','items_meat':'infografika_pixel_art_timecraft_żywność_i_netheri.png','hero':'plansza_timecraft_bohater_stroje_i_animacje.png','pets':'atlas_stworzeń_timecraft_zwierzęta_jaja_i_pożywi.png','ui':'a_highly_detailed_pixel_art_infographic_ui_design.png','core':'a_highly_detailed_updated_pixel_art_infographic_i.png','extended':'a_highly_detailed_pixel_art_infographic_in_the_sam.png','art_bible':'timecraft_pixelowa_księga_produkcyjna.png','initial_sprites':'a_detailed_pixel_art_sprite_sheet_in_a_clean_high.png','initial_watch':'a_highly_detailed_pixel_art_promotional_ui_concept.png','initial_full':'a_high_detail_colorful_minecraft_style_pixel_art.png','initial_ui':'a_detailed_pixel_art_ui_concept_board_for_a_watch.png','initial_extended':'a_detailed_pixel_art_sprite_sheet_ui_mockup_coll.png'}
for k,v in boards.items(): shutil.copy2(R/v,B/(k+'.png'))
# Preserve superseded boards as historical reference, never use as canonical source.
for k,v in {'environment_original':'plansza_atlasu_tekstur_środowiska_timecraft.png','items_original':'atlas_przedmiotów_timecraft_pixelowa_biblioteka_z.png','hero_original':'bohater_timecraft_stroje_i_animacje.png','ui_original':'timecraft_pikselowy_system_ui_i_animacji.png','core_original':'timecraft_biblioteka_ekranów_zegarka.png','extended_original':'biblioteka_ekranów_timecraft_w_stylu_pixel_art.png'}.items(): shutil.copy2(R/v,B/(k+'.png'))
I={k:Image.open(B/(k+'.png')).convert('RGB') for k in boards}
# Board coordinates below are measured on the 1408x1056 display, original image retained.
for k in ['environment','items','items_meat','hero','pets','ui','core','extended','art_bible']: I[k]=I[k].resize((1408,1056),Image.Resampling.LANCZOS)
N=Image.Resampling.NEAREST; L=Image.Resampling.LANCZOS
catalog=json.loads((C/'catalog.json').read_text()); manifest=json.loads((C/'assets_manifest.json').read_text()); screens=json.loads((C/'screens_manifest.json').read_text()); original_ids={x['id'] for x in manifest}; original_items={x['id'] for x in catalog['items']}; original_screens={x['id'] for x in screens}; items={x['id']:x for x in catalog['items']}; manifests={x['id']:x for x in manifest}; loc={l:json.loads((P/'locales'/f'{l}.json').read_text()) for l in ['en','pl']};
def add_asset(id,group,w=16,h=16,frames=1,cat=None):
 if id in manifests:return manifests[id]
 d=dict(id=id,group=group,width=w,height=h,frames=frames,phase='P3',catalog_id=cat,path=f'art/production/{group}/{id.split(".",1)[1]}.png',status='planned');manifest.append(d);manifests[id]=d;return d

def add_item(id,name,pl,kind='decor',biome='plains',source='shop',buildable=False,**kw):
 if id in items:return
 d=dict(id=id,name=name,kind=kind,biome=biome,tier='uncommon',source=source,buildable=buildable,sellable=False,module='build' if buildable else 'workshop' if kind in ['armor','cosmetic_gear'] else 'mine',name_key=f'item.{id}.name',**kw)
 catalog['items'].append(d);items[id]=d;loc['en'][d['name_key']]=name;loc['pl'][d['name_key']]=pl;add_asset('item.'+id,'items',cat=id)
 if buildable or kind=='block':add_asset('tile.'+id,'tiles',cat=id)
# Add content from revision boards, while preserving all v1.2 IDs. No unapproved combat mechanics.
wood_pl={'oak':('Oak','Dąb','Dębowe'),'birch':('Birch','Brzoza','Brzozowe'),'spruce':('Spruce','Świerk','Świerkowe'),'jungle':('Jungle','Dżungla','Tropikalne'),'cherry':('Cherry','Wiśnia','Wiśniowe'),'acacia':('Acacia','Akacja','Akacjowe'),'dark_oak':('Dark Oak','Ciemny dąb','Ciemnodębowe'),'mangrove':('Mangrove','Namorzyn','Namorzynowe'),'crimson':('Crimson','Szkarłat','Szkarłatne'),'warped':('Warped','Spaczony','Spaczone')}
for w,(en,pl,adj) in wood_pl.items():
 b='nether' if w in ['crimson','warped'] else 'cherry' if w=='cherry' else 'snow' if w=='spruce' else 'jungle' if w in ['jungle','mangrove'] else 'forest'
 log=w+('_stem' if w in ['crimson','warped'] else '_log'); add_item(log,en+(' Stem' if log.endswith('stem') else ' Log'),'Pień: '+pl,'block',b,'mine',True,tool='axe',hp=2,min_tool='hand')
 id=w+'_planks';add_item(id,en+' Planks',adj+' deski','material',b,'craft',True)
 if not any(r['output']==id for r in catalog['recipes']):catalog['recipes'].append(dict(id='make_'+id,output=id,qty=4,inputs={log:1}))
for id,en,pl in [('raw_beef','Raw Beef','Surowa wołowina'),('cooked_beef','Steak','Stek'),('raw_porkchop','Raw Porkchop','Surowy schab'),('cooked_porkchop','Cooked Porkchop','Pieczony schab'),('raw_chicken','Raw Chicken','Surowy kurczak'),('cooked_chicken','Cooked Chicken','Pieczony kurczak'),('melon_slice','Melon Slice','Kawałek arbuza'),('cookie','Cookie','Ciastko'),('cake_slice','Cake Slice','Kawałek ciasta'),('baked_potato','Baked Potato','Pieczony ziemniak'),('pumpkin_pie','Pumpkin Pie','Ciasto dyniowe'),('golden_apple','Golden Apple','Złote jabłko'),('raw_cod','Raw Cod','Surowy dorsz'),('cooked_cod','Cooked Cod','Pieczony dorsz'),('raw_salmon','Raw Salmon','Surowy łosoś'),('cooked_salmon','Cooked Salmon','Pieczony łosoś'),('golden_carrot','Golden Carrot','Złota marchewka'),('mushroom_stew','Mushroom Stew','Zupa grzybowa'),('beetroot_soup','Beetroot Soup','Zupa buraczkowa'),('dried_kelp','Dried Kelp','Suszone wodorosty')]:
 add_item(id,en,pl,'food','plains','shop',False)
# Cooked meat obtained by purchase/crafting, never kill pets. Optional recipes defined, no timed hunger.
for raw,cooked in [('raw_beef','cooked_beef'),('raw_porkchop','cooked_porkchop'),('raw_chicken','cooked_chicken'),('raw_cod','cooked_cod'),('raw_salmon','cooked_salmon'),('potato','baked_potato')]:catalog['recipes'].append(dict(id='cook_'+cooked,output=cooked,qty=1,inputs={raw:1,'coal':1}))
for tier,material,pl in [('wooden','oak_planks','Drewniany'),('stone','cobblestone','Kamienny'),('iron','iron_ingot','Żelazny'),('golden','gold_ingot','Złoty'),('diamond','diamond','Diamentowy'),('netherite','netherite_ingot','Netherytowy')]:
 for gear,cost,plname in [('helmet',5,'hełm'),('chestplate',8,'napierśnik'),('leggings',7,'nogawice'),('boots',4,'buty'),('sword',2,'miecz')]:
  id=f'{tier}_{gear}';add_item(id,id.replace('_',' ').title(),pl+' '+plname,'cosmetic_gear' if gear=='sword' else 'armor','nether' if tier=='netherite' else 'mine','craft',False,cosmetic_only=True)
  r=dict(id='make_'+id,output=id,qty=1,inputs={material:cost} if tier!='netherite' else {'netherite_ingot':1,'diamond_'+gear:1})
  if gear=='sword' and tier!='netherite':r['inputs']['stick']=1
  catalog['recipes'].append(r)
for id,pl in [('path_block','Ścieżka'),('podzol','Bielica'),('mud','Błoto'),('quartz_block','Blok kwarcu'),('end_stone','Kamień Endu'),('purpur_block','Purpurowy blok'),('orange_terracotta','Pomarańczowa terakota'),('white_terracotta','Biała terakota'),('coral_block','Blok koralowy'),('shell_block','Blok muszlowy'),('cactus_block','Blok kaktusa'),('seagrass_block','Blok trawy morskiej'),('kelp_block','Blok wodorostów'),('lily_pad','Lilia wodna'),('stalactite','Stalaktyt'),('stalagmite','Stalagmit'),('amethyst_cluster','Skupisko ametystu'),('crystal_block','Blok kryształu'),('diamond_ore','Ruda diamentu'),('coal_ore','Ruda węgla'),('redstone_ore','Ruda redstone'),('lapis_ore','Ruda lapis lazuli'),('netherite_block','Blok netherytu')]:
 add_item(id,id.replace('_',' ').title(),pl,'block','nether' if id=='netherite_block' else 'mine','shop',True)
for mat in ['stone','stone_bricks','cobblestone','bricks','deepslate','obsidian']:
 for pre in ['cracked','mossy','weathered']:
  id=f'{pre}_{mat}'; add_item(id,id.replace('_',' ').title(),{'cracked':'Popękany','mossy':'Omszały','weathered':'Zwietrzały'}[pre]+' '+loc['pl'].get('item.'+mat+'.name',mat),'block','mine','shop',True)
for mat in ['stone','cobblestone','brick','quartz','oak','deepslate','stone_brick','purpur','end_stone','basalt']:
 for suf in ['stairs','slab']:
  id=f'{mat}_{suf}';add_item(id,id.replace('_',' ').title(),('Schody' if suf=='stairs' else 'Płyta')+' – '+{'stone':'kamień','cobblestone':'bruk','brick':'cegła','quartz':'kwarc','oak':'dąb','deepslate':'łupek','stone_brick':'kamienne cegły','purpur':'purpur','end_stone':'kamień Endu','basalt':'bazalt'}[mat],'decor','mine','shop',True)
for id,pl in [('white_feather','Białe pióro'),('glass_bottle','Szklana butelka'),('red_potion','Czerwony eliksir'),('blue_potion','Niebieski eliksir'),('map','Mapa'),('compass','Kompas'),('chest','Skrzynia'),('key','Klucz'),('scroll','Zwój'),('red_crystal','Czerwony kryształ'),('blue_crystal','Niebieski kryształ'),('green_crystal','Zielony kryształ'),('purple_crystal','Fioletowy kryształ')]:add_item(id,id.replace('_',' ').title(),pl,'material' if id=='white_feather' else 'treasure','mine','shop')
# End-like art included; no new gameplay chapter or combat. New biome is explicitly optional.
catalog['biomes']['end']={'name':'End-like Realm','name_key':'biome.end.name','fallback_blocks':['end_stone','stone','oak_log'],'loot_weights':{'common':65,'uncommon':22,'rare':10,'special':3},'optional_expansion':True};loc['en']['biome.end.name']='End-like Realm';loc['pl']['biome.end.name']='Kraina Endu'
for suffix in ['day','night']:add_asset('biome.end_'+suffix,'biomes',212,520)
for mob,pl in [('creeper','Creeper'),('zombie','Zombie'),('skeleton','Szkielet'),('enderman','Enderman'),('spider','Pająk'),('slime','Szlam'),('villager','Osadnik')]:
 for anim,f in [('idle',2),('walk',4),('react',2)]:add_asset(f'mob.{mob}_{anim}','mobs',16,16,f)
 add_asset('mob.'+mob+'_portrait','mobs');loc['en']['mob.'+mob+'.name']=mob.title();loc['pl']['mob.'+mob+'.name']=pl
catalog['mobs']=[dict(id=x,role='merchant' if x=='villager' else 'peaceful_obstacle',combat=False,damage=0,animations=['idle','walk','react']) for x in ['creeper','zombie','skeleton','enderman','spider','slime','villager']]
for face in ['default','freckles','goggles','cap','excited','wink','smile','focus','surprised','happy','joy','sad','sleepy','angry','determined','open_mouth','brown_hair_light_skin','blonde_hair_light_skin','black_hair_light_skin','red_hair_light_skin','pink_hair_light_skin','brown_hair_dark_skin','black_hair_dark_skin'] :add_asset('face.'+face,'faces')
for outfit in ['casual_explorer_a','casual_adventurer_b','creative','builder','winter','jungle','farmer','miner','iron_armor','gold_armor','diamond_armor','netherite_armor','wood_armor','stone_armor']:
 for pose,frames in [('idle',2),('walk',4),('mine',4),('jump',4),('hold',1)]:add_asset('outfit.'+outfit+'_'+pose,'outfits',16,24,frames)
for anim,f in [('walk_side',4),('walk_front',4),('walk_back',4),('mine_hit_1',4),('mine_hit_2',4),('hold_pickaxe',4),('hold_shovel',4),('hold_axe',4),('hold_fishing_rod',4),('feed_pet',4),('push_cart',4),('celebrate',4),('eat',4),('sleep',2),('pet_stroke',4),('place_block',4),('cast_rod',4),('reel_rod',4),('tilt_mine',4),('return_home',4),('front',1),('back',1),('side_left',1),('side_right',1)]:add_asset('hero.'+anim,'hero',16,24,f)
for x in ['chest_open','trophy_pop','torch_flicker','pet_blink','chicken_peck','fish_swim','bee_hover','minecart_jump','sparkle','dust','glow','loot_popup','hatch','heart_pop','bubble','water_ripple','block_break','footsteps','cart_slow','cart_roll','food_eat','craft_complete','trade_complete','build_place','build_erase','reward_pack','moon_glow','cloud_drift','pet_feed','clock_tick','academy_correct','academy_hint','quest_complete','door_open','sleep_zzz','wolf_tail','cat_purr','fish_feed','seed_scatter','compass_turn','tool_break'] :add_asset('fx.'+x,'fx',16,16,4)
for x in ['logo','sun','moon','cloud','tree','house','fence','water','grass_edge','rail','rail_support','lava','cart','villager_stall','clock_frame','date_sign','watchface_frame','academy_teacher','academy_blackboard','academy_book','academy_globe','reward_satchel','speech_bubble','zzz','step_marker','map_pin','energy_full','energy_half','energy_empty','heart_half','hunger_half','mail','event','reward','stats','rank','social','cloud_icon','warning','success','toggle_on','toggle_off','slider_track','slider_thumb','stepper_minus','stepper_plus','dropdown','tab_selected','tab_unselected','panel_header','panel_popup','price_tag','quest_card','cooldown_card','lock_card','trophy_frame','achievement_badge','parent_controls','button_primary','button_secondary','button_back','button_play','button_confirm','button_cancel']:
 add_asset('ui.'+x,'ui',64 if x=='logo' else 16,24 if x=='logo' else 16)
for state in ['normal','pressed','disabled']:
 for x in ['primary','secondary','back','play','confirm','cancel']:add_asset(f'ui.button_{x}_{state}','ui')
for b in catalog['biomes']:
 add_asset('badge.'+b,'biome_badges')
for b in ['grass','sand','snow','water','path','stone','moss','ice']:
 for x in ['center','edge','corner','t_junction','cross','inner_corner']:add_asset('autotile.'+b+'_'+x,'autotiles')
for x in ['count_tokens','math_board','letter_card','word_card','pattern_red_square','pattern_blue_triangle','pattern_yellow_circle','memory_chest','robot_goal','robot_wall','sort_bin','mosaic_palette','clock_numbers','compass_rose','balance_target','walk_reward','walk_footprints']:add_asset('academy.'+x,'academy')
# Source maps with exact explicit coordinates. Asset source and derivative status are recorded.
source={}; tile_source={}; pet_sources={}; egg_sources={}; hero_sources={}; ui_sources={};
def row(dst,board,names,centers,y,w,h=None):
 for name,x in zip(names.split(),centers):dst[name]=(board,(x-w/2,y-(h or w)/2,x+w/2,y+(h or w)/2))
row(tile_source,'environment','grass_block dirt path_block rooted_dirt podzol sand red_sand gravel clay mud',[52,121,188,257,324,388,454,518,584,648],120,48)
row(tile_source,'environment','stone cobblestone deepslate granite diorite andesite tuff calcite obsidian snow',[53,122,189,257,324,388,454,518,584,649],221,48)
row(tile_source,'environment','oak_log birch_log spruce_log jungle_log cherry_log acacia_log dark_oak_log mangrove_log warped_stem',[687,731,773,817,861,906,952,996,1040],113,35)
row(tile_source,'environment','oak_planks birch_planks spruce_planks jungle_planks cherry_planks',[1114,1177,1240,1302,1364],115,43)
row(tile_source,'environment','acacia_planks dark_oak_planks mangrove_planks crimson_planks warped_planks',[1114,1177,1240,1302,1364],182,43)
row(tile_source,'environment','bricks stone_bricks glass white_stained_glass_pane quartz_block glowstone',[694,752,806,863,918,974],243,38)
row(tile_source,'environment','red_stained_glass_pane orange_stained_glass_pane yellow_stained_glass_pane lime_stained_glass_pane green_stained_glass_pane cyan_stained_glass_pane',[1044,1108,1172,1236,1302,1366],287,32,25)
row(tile_source,'environment','blue_stained_glass_pane purple_stained_glass_pane magenta_stained_glass_pane pink_stained_glass_pane white_stained_glass_pane black_stained_glass_pane',[1044,1108,1172,1236,1302,1366],330,32,25)
row(tile_source,'environment','coral_block shell_block orange_terracotta white_terracotta cactus_block moss_block azalea_roots seagrass_block kelp_block',[43,103,159,214,267,322,377,430,489],375,39)
row(tile_source,'environment','basalt blackstone end_stone purpur_block',[566,628,689,750],374,39)
row(tile_source,'environment','emerald_ore diamond_ore iron_ore gold_ore copper_ore coal_ore redstone_ore lapis_ore amethyst_cluster crystal_block ancient_debris',[844,897,950,1001,1054,1107,1159,1210,1263,1316,1369],406,35)
row(tile_source,'environment','stone cracked_stone mossy_stone stone_bricks cracked_stone_bricks mossy_stone_bricks cobblestone cracked_cobblestone mossy_cobblestone',[55,129,199,282,353,422,496,565,636],519,40)
row(tile_source,'environment','bricks cracked_bricks mossy_bricks deepslate cracked_deepslate obsidian obsidian cracked_obsidian mossy_obsidian',[55,129,199,282,353,422,496,565,636],609,40)
row(source,'environment','stone_stairs stone_slab cobblestone_stairs cobblestone_slab brick_stairs brick_slab quartz_stairs quartz_slab oak_stairs oak_slab',[731,799,869,937,1007,1075,1147,1215,1286,1355],510,57,51)
row(source,'environment','deepslate_stairs deepslate_slab stone_brick_stairs stone_brick_slab purpur_stairs purpur_slab end_stone_stairs end_stone_slab basalt_stairs basalt_slab',[731,799,869,937,1007,1075,1147,1215,1286,1355],599,57,48)
row(tile_source,'environment','oak_leaves spruce_leaves jungle_leaves cherry_leaves vines lily_pad coral_block sponge stalactite stalagmite',[777,847,911,978,1047,1116,1183,1244,1313,1371],725,43)
# Items latest board. Separate older board for pet treats and supplemental reference sprite atlas.
row(source,'items','emerald diamond iron_ingot gold_ingot copper_ingot netherite_ingot coal',[345,417,490,562,636,708,783],130,53)
row(source,'items','stick wheat_seeds wheat bamboo cocoa_beans white_wool black_wool white_feather',[878,950,1020,1084,1154,1226,1297,1366],127,51)
row(source,'items','apple carrot potato beetroot bread sweet_berries glow_berries honey raw_beef cooked_beef raw_porkchop cooked_porkchop raw_chicken cooked_chicken melon_slice pumpkin sweet_berries cookie cake_slice milk',[42,94,145,194,246,297,348,398,448,499,548,599,650,700,745,786,835,881,928,976],288,43)
row(source,'items_meat','fish_treat tropical_fish_treat',[454,504],289,44)
row(source,'items','flower seagrass kelp coral_piece nautilus_shell pearl',[1054,1116,1178,1240,1303,1364],288,49)
row(source,'items','glass_bottle red_potion blue_potion map compass torch chest key scroll',[53,126,198,276,350,420,492,563,635],425,60)
row(source,'items','red_crystal blue_crystal green_crystal purple_crystal',[729,813,895,978],425,61)
row(source,'items','trophy_bronze trophy_silver trophy_gold trophy_special',[1084,1174,1261,1355],423,66)
for typ,xs in [('pickaxe',[54,132,211,290,365,442]),('shovel',[537,613,690,766,844,919]),('axe',[990,1066,1144,1222,1299,1368])]:row(source,'items',' '.join(t+'_'+typ for t in ['wooden','stone','iron','golden','diamond','netherite']),xs,555,64,61)
row(source,'items','shears fishing_rod',[60,155],678,70,62)
row(source,'items','wooden_sword stone_sword iron_sword golden_sword diamond_sword netherite_sword',[270,336,402,468,535,604],678,54,60)
for tier,xs in zip(['wooden','stone','iron','golden','diamond','netherite'],[[42,98,153,216],[314,372,431,489],[546,600,654,704],[755,810,867,921],[970,1024,1078,1132],[1194,1254,1310,1370]]):row(source,'items',' '.join(tier+'_'+x for x in ['helmet','chestplate','leggings','boots']),xs,838,45,43)
row(source,'items','lantern flower_pot bookshelf banner oak_door oak_fence bench sign table chair',[64,158,253,343,440,534,625,720,815,895],970,72,78)
# Initial clean atlas: only crop isolated sprites; these have consistent straight silhouettes.
row(source,'initial_sprites','raw_cod raw_salmon golden_apple pumpkin_pie cake mushroom_stew',[1046,1115,123,720,802,1192],770,65,68)
row(source,'initial_sprites','wheat_seeds wheat melon_slice raw_chicken cooked_beef',[427,352,640,975,900],770,66,72)
row(source,'initial_sprites','oak_sapling fern sweet_berries dandelion pink_tulip decorative_fly_agaric porcini',[1060,1186,1247,1307,1367,1431,1498],320,62,70)
row(source,'initial_sprites','string netherite_scrap amethyst rock_crystal lapis_lazuli redstone',[0,882,543,613,747,675],493,65,68);source.pop('string',None)
row(source,'initial_sprites','egg milk',[0,1407],772,67,65);source.pop('egg',None)
row(source,'initial_sprites','emerald_block diamond_block gold_block',[1370,1290,1140],494,69,66)
# actual ores in clean sprite board are 3-D; use 2-D tile for block skins when available.
# Pet sheet row groups: coordinates for animal and its own egg.
def prow(names,xs,y,ey,w=42,h=36):
 row(pet_sources,'pets',names,xs,y,w,h);row(egg_sources,'pets',names,xs,ey,30,30)
prow('chicken_white chicken_brown chicken_gray',[121,190,256],170,235,40,39)
prow('cow_brown cow_black cow_spotted mooshroom_red mooshroom_brown',[406,466,526,586,652],169,235,45,40)
prow('sheep_white sheep_gray sheep_black sheep_brown sheep_pink sheep_yellow sheep_lime sheep_cyan sheep_blue sheep_purple',[812,874,937,1000,1063,1125,1187,1248,1308,1370],167,235,48,38)
prow('pig_pink pig_spotted',[126,203],349,410,45,40)
prow('wolf_gray wolf_white wolf_black wolf_brown',[368,424,479,535],349,410,43,38)
prow('cat_ginger cat_black cat_white cat_gray cat_tabby cat_calico cat_siamese',[681,732,784,834,884,935,984],350,410,42,37)
prow('rabbit_white rabbit_brown rabbit_black rabbit_gold rabbit_spotted',[1132,1190,1247,1306,1367],350,410,38,40)
prow('fox_ginger fox_snowy',[124,190],518,569,49,35)
prow('bee_gold',[360],516,570,45,38)
prow('parrot_red parrot_blue parrot_green parrot_yellow parrot_gray',[530,582,635,685,738],516,570,37,41)
prow('panda_normal panda_brown panda_playful',[885,947,1012],515,570,49,36)
prow('axolotl_pink axolotl_brown axolotl_gold axolotl_cyan axolotl_blue',[1165,1217,1269,1320,1371],515,570,47,38)
prow('tropical_fish_orange tropical_fish_blue tropical_fish_yellow tropical_fish_cyan tropical_fish_pink cod salmon pufferfish',[121,195,268,341,413,469,523,580],666,716,43,33)
prow('turtle',[763],666,718,52,36);prow('dolphin',[987],666,718,56,36)
prow('frog_green frog_orange frog_white',[1197,1277,1350],668,718,43,39)
prow('horse_white horse_brown horse_black horse_spotted',[110,167,223,277],816,871,44,40)
prow('llama_white llama_brown llama_gray',[421,472,522],815,871,40,42)
prow('goat',[680],815,871,44,39);prow('camel',[868],815,871,48,39);prow('polar_bear',[1078],815,871,48,38);prow('strider',[1312],815,871,48,40)
# Hero face, outfit, motion cells (source corrected board).
row(hero_sources,'hero','default freckles goggles cap excited wink smile focus',[963,1022,1078,1136,1194,1252,1310,1369],118,47,43)
row(hero_sources,'hero','surprised happy joy sad sleepy angry determined open_mouth',[963,1022,1078,1136,1194,1252,1310,1369],187,47,43)
row(hero_sources,'hero','brown_hair_light_skin blonde_hair_light_skin black_hair_light_skin red_hair_light_skin pink_hair_light_skin brown_hair_dark_skin black_hair_dark_skin',[85,219,358,492,630,765,900],301,70,50)
row(hero_sources,'hero','casual_explorer_a casual_adventurer_b creative builder winter jungle farmer miner iron_armor gold_armor diamond_armor netherite_armor',[89,205,315,426,535,647,758,866,1005,1118,1225,1336],439,66,76)
row(hero_sources,'hero','front side_right back side_left',[659,732,804,876],172,61,83)
# UI source crops; use initial sprite kit where easier.
row(ui_sources,'ui','settings mail event reward stats',[41,97,153,210,265],345,38,38)
row(ui_sources,'ui','book trophy social cloud_icon help',[41,97,153,210,265],394,39,39)
row(ui_sources,'ui','heart_full heart_half heart_empty energy_full energy_half energy_empty hunger_full hunger_half hunger_empty',[26,53,79,119,145,171,210,237,265],485,20,22)
row(ui_sources,'ui','warning success info',[57,145,234],970,55,50)
row(ui_sources,'ui','slot_empty slot_active slot_locked',[341,425,502],381,62,62)
row(ui_sources,'ui','toggle_on toggle_off',[613,713],355,65,29)
row(ui_sources,'ui','crack_1 crack_2 crack_3',[683,753,825],613,47,41)
row(ui_sources,'ui','chest_closed chest_open',[335,478],732,47,44)
row(ui_sources,'ui','torch',[735],733,24,43)
row(ui_sources,'ui','cart',[907],821,52,36)
row(ui_sources,'ui','map_pin',[228],690,41,43)
row(ui_sources,'initial_sprites','play home pickaxe workshop market friends build book map trophy lock',[493,589,679,776,875,974,1075,1175,1277,1378,1476],942,81,82)
# biome scenes from environment board as an approved art source; crop miniature, use as upper region, tile foreground.
biome_xy={'plains':(77,946),'forest':(77,946),'mine':(211,946),'snow':(340,946),'jungle':(459,946),'desert':(579,946),'ocean':(697,946),'cherry':(818,946),'nether':(939,946),'end':(1026,946),'lush':(460,946)}
# Helpers: cut backgrounds only on border-connected pixels, preserve dark internal details; exact dimensions on export.
meta={}; imgs={};
def crop(ref):
 board,box=ref;return I[board].crop(tuple(round(v) for v in box)).convert('RGBA')
def cut(ref,size=(16,16),opaque=False):
 im=crop(ref); ar=np.array(im); rgb=ar[:,:,:3].astype(float); h,w=ar.shape[:2]
 if not opaque:
  # border-connected low-luminance purple/navy backdrop, not all dark details
  bg=np.median(np.concatenate([rgb[:2].reshape(-1,3),rgb[-2:].reshape(-1,3),rgb[:,:2].reshape(-1,3),rgb[:,-2:].reshape(-1,3)]),axis=0)
  dist=np.linalg.norm(rgb-bg,axis=2); candidate=(dist<38)|((rgb.max(2)<57)&(rgb[:,:,2]>=rgb[:,:,0]-6)); mask=np.zeros((h,w),bool); q=collections.deque()
  for x in range(w):q.extend([(0,x),(h-1,x)])
  for y in range(h):q.extend([(y,0),(y,w-1)])
  while q:
   y,x=q.popleft()
   if not(0<=y<h and 0<=x<w) or mask[y,x] or not candidate[y,x]:continue
   mask[y,x]=1;q.extend([(y-1,x),(y+1,x),(y,x-1),(y,x+1)])
  ar[mask,3]=0;im=Image.fromarray(ar);box=im.getbbox();im=im.crop(box) if box else im
  im.thumbnail(size,L); # preserve proportions, then pixel quantize through direct downsampling
  # scale up if source crop already smaller than target, otherwise thumbnail was enough
  out=Image.new('RGBA',size);out.alpha_composite(im,((size[0]-im.width)//2,(size[1]-im.height)//2));ar=np.array(out);ar[:,:,3]=np.where(ar[:,:,3]>110,255,0);return Image.fromarray(ar)
 return im.resize(size,L).convert('RGBA')
def pixelize(im):
 ar=np.array(im.convert('RGBA'));ar[:,:,:3]=((ar[:,:,:3].astype(np.uint16)//8)*8).astype('uint8');ar[ar[:,:,3]==0,:3]=0;return Image.fromarray(ar)
colors={'white':'#dddce1','orange':'#e68139','magenta':'#bc58a5','light_blue':'#8fcde7','yellow':'#edc648','lime':'#95cf44','pink':'#e68db5','gray':'#646571','light_gray':'#a7a7a7','cyan':'#41b8c5','purple':'#9664c7','blue':'#496cce','brown':'#9e6d44','green':'#459858','red':'#c84947','black':'#38343e'}
def tint(im,color,strength=.75,selector=None):
 from PIL import ImageColor
 target=np.array(ImageColor.getrgb(color));a=np.array(im.convert('RGBA'));v=a[:,:,:3].mean(2); target=target.astype(float); scale=np.clip(v/(max(1,v[a[:,:,3]>0].mean()) if (a[:,:,3]>0).any() else 120),.35,1.65);col=np.clip(target[None,None,:]*scale[:,:,None],0,255);mask=a[:,:,3]>0
 if selector is not None:mask=mask&selector(a)
 a[:,:,:3][mask]=(a[:,:,:3][mask]*(1-strength)+col[mask]*strength).astype(np.uint8);return pixelize(Image.fromarray(a))
def hue_for(id):
 h=int(hashlib.sha256(id.encode()).hexdigest()[:8],16)%360/360;return '#%02x%02x%02x'%tuple(int(x*255) for x in colorsys.hsv_to_rgb(h,.55,.86))
def save_asset(m,frames,method,src,review=True):
 w,h,n=m['width'],m['height'],m['frames']; frames=[pixelize(i.resize((w,h),N)) for i in frames];out=Image.new('RGBA',(w*n,h))
 for k in range(n):out.alpha_composite(frames[k%len(frames)],(k*w,0))
 path=P/m['path'];path.parent.mkdir(parents=True,exist_ok=True);out.save(path,optimize=True);imgs[m['id']]=frames[0];m.update(status='generated_review_required' if review else 'extracted_review_required',method=method,source=src,frame_layout='horizontal',image_width=out.width,image_height=out.height,sha256=hashlib.sha256(path.read_bytes()).hexdigest());meta[m['id']]=m

def reftext(ref):return ref[0]+':'+','.join(str(round(x)) for x in ref[1])
# named family derivations: explicit mappings, not arbitrary substitution for unique objects
alias={'packed_dirt':'dirt','clay_rich_dirt':'clay','meadow_moss_block':'moss_block','birch_leaves':'oak_leaves','bark':'oak_log','knotty_log':'oak_log','marble':'calcite','blue_clay_block':'clay','light_moss':'moss_block','dripstone':'stalactite','packed_snow':'snow','blue_ice':'ice','bamboo_block':'bamboo','sandstone':'sand','red_sandstone':'red_sand','raw_terracotta':'orange_terracotta','sea_gravel':'gravel','pearl_sand':'sand','dark_prismarine':'prismarine','sea_lantern':'glowstone','pink_moss':'moss_block','cherry_bark':'cherry_log','smooth_basalt':'basalt','soul_sand':'sand','decorative_magma_block':'glowstone','crimson_stem':'mangrove_log','ice':'glass','prismarine':'stone','netherrack':'stone','nether_quartz':'rock_crystal','netherite_block':'netherite_ingot','diamond_block':'diamond_ore','gold_block':'gold_ore','emerald_block':'emerald_ore','oak_window':'glass','oak_step':'oak_stairs','red_roof':'bricks','green_roof':'bricks','blue_roof':'bricks','miniature_well':'stone_bricks','decorative_chest':'chest','birch_door':'oak_door','oak_beam':'oak_log','oak_fence_gate':'oak_fence','stone_pillar':'stone_bricks','crystal_lamp':'lantern','iron_bars':'oak_fence','stone_mosaic':'stone_bricks','hanging_garden':'flower_pot','moss_planter':'flower_pot','flower_lamp':'lantern','snow_lantern':'lantern','ice_pillar':'ice','spruce_door':'oak_door','bamboo_fence':'oak_fence','bamboo_mat':'oak_planks','tropical_roof':'oak_planks','desert_mosaic':'sand','sandstone_pillar':'sand','ceramic_planter':'flower_pot','shell_lamp':'lantern','coral_vase':'flower_pot','glass_tunnel':'glass','cherry_door':'oak_door','cherry_lantern':'lantern','quartz_pillar':'quartz_block','crimson_gate':'oak_fence','glowstone_lamp':'glowstone','meat_treat':'raw_beef','cactus':'cactus_block','melon':'melon_slice','egg':'chicken_white_spawn_egg','wool':'white_wool','string':'white_feather','mushroom':'porcini','crimson_fungus':'decorative_fly_agaric','warped_fungus':'decorative_fly_agaric','sugar_cane':'bamboo','raw_salmon':'raw_cod','cooked_cod':'raw_cod','cooked_salmon':'raw_salmon','baked_potato':'potato','golden_carrot':'carrot','beetroot_soup':'mushroom_stew','dried_kelp':'kelp'}
# tiles from initial atlas where not on revised environment sheet
row(tile_source,'initial_sprites','ice netherrack',[932,1084],590,65,68)
# Not directly mapped: use marked shape/palette derivatives from closest named family.
def family(id):
 if id in alias:return alias[id]
 if id.endswith('_wool'):return 'white_wool'
 if id.endswith('_stained_glass_pane'):return 'glass'
 if id.startswith(('cracked_','mossy_','weathered_')):return id.split('_',1)[1]
 k=items.get(id,{}).get('kind')
 if k=='gem':
  if any(w in id for w in ['pearl','opal','moonstone']):return 'pearl'
  if any(w in id for w in ['silver','tin','hematite','magnetite','pyrite']):return 'iron_ingot'
  if any(w in id for w in ['amethyst','crystal','quartz','calcite','selenite','fluorite']):return 'rock_crystal'
  return 'diamond'
 if k=='plant':
  if 'seed' in id:return 'wheat_seeds'
  if 'sapling' in id or any(w in id for w in ['azalea','palm','leaf','fern','bush','roots','vines']):return 'oak_sapling'
  if 'coral' in id:return 'coral_piece'
  if 'berry' in id:return 'sweet_berries'
  if 'cone' in id or 'acorn' in id:return 'cocoa_beans'
  return 'flower'
 if k=='treasure':
  for key,val in [('coin','gold_ingot'),('button','iron_ingot'),('bell','trophy_gold'),('map','map'),('compass','compass'),('key','key'),('crown','golden_helmet'),('shell','nautilus_shell'),('leaf','oak_leaves'),('star','trophy_special'),('lamp','lantern'),('jug','flower_pot'),('tablet','scroll'),('watch','compass'),('brooch','pearl'),('medallion','emerald'),('amulet','diamond'),('figurine','trophy_silver'),('mask','stone_helmet')]:
   if key in id:return val
  return 'blue_crystal'
 return None
# exact pet variants not depicted in board use same-species derivation
pet_alias={'wolf_spotted':'wolf_gray','tropical_fish_striped':'tropical_fish_orange','tropical_fish_spotted':'tropical_fish_orange','tropical_fish_white':'tropical_fish_blue'}
for col in colors:
 if 'sheep_'+col not in pet_sources:pet_alias['sheep_'+col]='sheep_white'
def pet_sprite(id,egg=False):
 table=egg_sources if egg else pet_sources;id=id.removesuffix('_spawn_egg')
 if id in table:return cut(table[id]),'reference_crop',reftext(table[id])
 base=pet_alias.get(id)
 if not base:
  cand=[k for k in table if k.split('_')[0]==id.split('_')[0]];base=cand[0] if cand else 'chicken_white'
 im=cut(table[base]); col=next((v for k,v in sorted(colors.items(),key=lambda z:-len(z[0])) if id.endswith('_'+k)),hue_for(id));
 # only recolor wool body, preserve face and legs where possible
 if id.startswith('sheep_') and not egg:
  im=tint(im,col,.9,lambda a: (a[:,:,0].astype(int)-a[:,:,1].astype(int)<25)&(a[:,:,1].astype(int)-a[:,:,2].astype(int)<25)&(a[:,:,:3].mean(2)>80))
 else:im=tint(im,col,.65)
 return im,'palette_variant',reftext(table[base])+'; variant '+id
# Source-based conversion and clearly marked unresolved prototypes

def item_sprite(id,tile=False,seen=None):
 seen=set() if seen is None else seen
 if id in seen:return None,'unresolved','recursive family'
 if id=='nether_quartz_ore':
  base=cut(tile_source['stone'],opaque=True);im=tint(base,'#873a42',.8);d=ImageDraw.Draw(im);
  for x,y in [(2,3),(9,2),(5,9),(11,11)]:
   d.rectangle((x,y,x+2,y+2),fill='#c7b9b2');d.point((x,y),fill='#fff0e1');d.point((x+1,y+2),fill='#79686b')
  return im,'authored_tile_draft','stone reference + hand-placed quartz inclusions'
 if id=='melon':
  im=Image.new('RGBA',(16,16));d=ImageDraw.Draw(im);d.rectangle((1,1,14,14),fill='#4c822d');
  for x in [2,6,10,14]:
   d.rectangle((x,2,min(x+1,14),13),fill='#83b848');d.point((x,5),fill='#b0d569')
  d.line((2,1,13,1),fill='#b0d569');d.line((1,14,14,14),fill='#335d2b');return im,'authored_tile_draft','melon stripe sprite'
 seen.add(id)
 if id.endswith('_spawn_egg'):return pet_sprite(id,True)
 if id in pet_sources or items.get(id,{}).get('kind')=='pet':return pet_sprite(id)
 if tile and id in tile_source:return cut(tile_source[id],opaque=True),'reference_crop',reftext(tile_source[id])
 if id in source:return cut(source[id]),'reference_crop',reftext(source[id])
 if id in tile_source:return cut(tile_source[id],opaque=True),'reference_crop',reftext(tile_source[id])
 base=family(id)
 if base:
  im,method,src=item_sprite(base,tile,seen)
  if im is not None:
   col=next((v for k,v in sorted(colors.items(),key=lambda z:-len(z[0])) if id.startswith(k+'_')),hue_for(id))
   col={'ruby':'#d93956','sapphire':'#376dcc','topaz':'#dfa534','jade':'#459e68','amber':'#cb832c','onyx':'#393644','garnet':'#aa3b59','pyrite':'#c3a452','malachite':'#3e995c','rose_quartz':'#e7a0bd','red_quartz':'#cf5264','citrine':'#eeb44f','amethyst':'#9c5fc7','fluorite':'#70b3a5','rock_crystal':'#e9edf7','black_pearl':'#655b83','moonstone':'#c4d2ec','opal':'#d5e0dc','hematite':'#65666d','magnetite':'#45464d','native_silver':'#c5c6cf','tin_ore':'#9b9faa'}.get(id,col)
   if id.startswith('mossy_'):col='#72924b'
   if id.startswith('cracked_'):col='#77747c'
   # structural variants beyond exact illustration are prototype derivatives, not final distinct assets.
   return tint(im,col,.65),'family_derivative',base+'; '+src
 return None,'unresolved','no equivalent on reference boards'
# Primitive purpose-specific UI only; not substituting generic random icons.
def ui_draw(id,sz=(16,16)):
 im=Image.new('RGBA',sz);d=ImageDraw.Draw(im);w,h=sz;v=id.split('.')[-1]; fg='#e9e3f2'; dark='#312c42'; green='#83cc46'; gold='#eac35c'
 if v.startswith('button') or v.startswith('panel') or v.startswith('slot') or v.startswith('tab') or v.endswith('_card') or v.endswith('_frame') or v in ['price_tag','parent_controls','progress_bg','progress_fill','slider_track','slider_thumb','dropdown']:
  fill=green if ('play' in v or 'confirm' in v or 'fill' in v) else '#a6434f' if 'cancel' in v else '#706088' if 'primary' in v or 'selected' in v else dark
  if 'disabled' in v:fill='#484656'
  if 'pressed' in v:fill='#453b5e'
  d.rounded_rectangle((0,0,w-1,h-1),radius=2,fill=fill,outline='#b9abc9',width=1);d.line((2,1,w-3,1),fill='#d5c6e1');d.line((2,h-2,w-3,h-2),fill='#191825');return im
 if v in ['back','next','arrow_up','arrow_down','arrow_left','arrow_right','play','stepper_minus','stepper_plus']:
  if v in ['stepper_minus','stepper_plus']:d.rectangle((3,7,12,8),fill=fg);d.rectangle((7,3,8,12),fill=fg if v.endswith('plus') else (0,0,0,0));return im
  d.polygon([(3,3),(13,8),(3,13)],fill=fg);return im.rotate({'back':180,'arrow_left':180,'arrow_up':90,'arrow_down':270}.get(v,0))
 if v in ['confirm','check','success']:d.line([(2,8),(6,12),(14,3)],fill=green,width=3);return im
 if v in ['cancel','close','error']:d.line((3,3,12,12),fill='#e66b72',width=3);d.line((12,3,3,12),fill='#e66b72',width=3);return im
 if v in ['battery']:d.rectangle((1,4,13,12),outline=fg,width=1);d.rectangle((14,6,15,10),fill=fg);d.rectangle((3,6,11,10),fill=green);return im
 if v in ['steps','footsteps','walk_footprints','step_marker']:d.ellipse((2,6,6,13),fill=fg);d.ellipse((9,1,13,8),fill=fg);return im
 if v in ['clock','cooldown','analog_clock_face','compass_rose','clock_numbers']:d.ellipse((1,1,14,14),fill=dark,outline=gold,width=2);d.line((8,8,8,3),fill=fg,width=2);d.line((8,8,12,10),fill=fg,width=2);return im
 if v in ['analog_clock_hand_hour','analog_clock_hand_minute']:d.line((8,8,8,3 if v.endswith('hour') else 1),fill=fg,width=2);return im
 if v in ['pattern_red_square','pattern_blue_triangle','pattern_yellow_circle']: 
  if 'square' in v:d.rectangle((3,3,12,12),fill='#dd5550',outline='#ffaaa0')
  elif 'triangle' in v:d.polygon([(8,2),(14,13),(2,13)],fill='#528be8')
  else:d.ellipse((2,2,13,13),fill=gold)
  return im
 if v in ['sun','moon','sparkle','glow','particle','moon_glow']:d.polygon([(8,0),(10,6),(15,8),(10,10),(8,15),(6,10),(0,8),(6,6)],fill=gold if v!='moon' else '#e4e6f4');return im
 if v in ['bubble','water_ripple']:d.ellipse((3,3,12,12),outline='#a5e8ff',width=1);d.point((5,5),fill='#e6fcff');return im
 if v in ['pause']:d.rectangle((4,3,6,13),fill=fg);d.rectangle((10,3,12,13),fill=fg);return im
 if v in ['rail','rail_support']:d.rectangle((0,6,15,9),fill='#a6a6b0');d.rectangle((0,11,15,13),fill='#94683b');return im
 if v in ['water','lava']:d.rectangle((0,0,15,15),fill='#267ec3' if v=='water' else '#ef6b27');d.line((1,3,6,3),fill='#92e5ff' if v=='water' else '#ffda53',width=2);return im
 if v in ['robot']:d.rectangle((3,2,12,11),fill='#919da8',outline='#d0dce1');d.rectangle((5,5,6,6),fill='#3a4351');d.rectangle((9,5,10,6),fill='#3a4351');d.rectangle((5,12,10,14),fill='#6a7785');return im
 if v in ['lock','unlock']:d.arc((4,1,11,10),180,360,fill=fg,width=2);d.rectangle((3,7,12,14),fill='#8f859e',outline=fg);return im
 if v in ['warning','info','help']:d.polygon([(8,1),(15,14),(1,14)],fill=gold);d.line((8,5,8,9),fill=dark,width=2);d.point((8,11),fill=dark);return im
 if v in ['zoom']:d.ellipse((1,1,10,10),outline=fg,width=2);d.line((10,10,14,14),fill=fg,width=2);return im
 if v in ['undo']:d.arc((3,3,14,14),190,350,fill=fg,width=2);d.polygon([(1,5),(7,1),(7,9)],fill=fg);return im
 if v in ['eraser']:d.polygon([(2,9),(8,3),(14,8),(8,14)],fill='#c7a6bb',outline=fg);return im
 if v in ['filter']:d.polygon([(1,2),(14,2),(10,7),(10,13),(6,13),(6,7)],fill=fg);return im
 if v in ['motion']:d.line((2,12,12,2),fill=fg,width=3);d.arc((1,1,13,13),0,100,fill=gold,width=2);return im
 if v in ['hand']:d.rectangle((4,5,11,13),fill='#dcaa7d');d.rectangle((6,1,8,7),fill='#dcaa7d');return im
 if v in ['cloud']:d.rectangle((2,7,14,12),fill='#cce8f4');d.rectangle((5,4,10,8),fill='#edf5fa');return im
 if v in ['language']:d.ellipse((1,1,14,14),outline=fg,width=1);d.ellipse((5,1,10,14),outline=fg);d.line((1,8,14,8),fill=fg);return im
 if v in ['speech_bubble','zzz']:d.rounded_rectangle((1,2,14,11),radius=2,fill=fg);d.polygon([(3,10),(3,15),(8,10)],fill=fg);return im
 if v in ['logo']:return None
 return None
# Original logo from approved style anchor: isolate only branded graphic, not date or scenery.
logo_ref=Image.open(P/'art/reference/02_watchface_gameplay.png').convert('RGBA').crop((49,92,279,145));# Remove blue sky from the approved wordmark crop, retaining the warm letter faces and outlines.
la=np.array(logo_ref);rr,gg,bb=[la[:,:,i].astype(int) for i in range(3)];mask=(bb>rr+14)&(gg>rr+12);la[mask,3]=0;logo_ref=Image.fromarray(la).resize((115,26),L)
# Character animations: exact row frames on board, and purposeful simple derivation for unpictured actions.
hero_rows={ 'idle':('left',602), 'walk':('left',668), 'walk_side':('left',668),'walk_front':('left',668),'walk_back':('left',735),'mine':('left',800),'mine_hit_1':('left',800),'mine_hit_2':('left',866),'jump':('left',937),'hold':('right',600),'hold_pickaxe':('right',600),'hold_shovel':('right',667),'hold_fishing_rod':('right',734),'feed_pet':('right',801),'push_cart':('right',867),'celebrate':('right',935)}
def hero_frame(id,n,w,h):
 if id in hero_rows:
  side,y=hero_rows[id]; xs=[219,305,393,480] if side=='left' else [795,894,990,1080];ref=('hero',(xs[n%4]-34,y-28,xs[n%4]+34,y+29));return cut(ref,(w,h)),reftext(ref)
 if id in hero_sources:return cut(hero_sources[id],(w,h)),reftext(hero_sources[id])
 base={'hold_axe':'hold_pickaxe','eat':'feed_pet','sleep':'idle','pet_stroke':'feed_pet','place_block':'mine_hit_1','cast_rod':'hold_fishing_rod','reel_rod':'hold_fishing_rod','tilt_mine':'mine_hit_2','return_home':'walk','side_left':'side_left','side_right':'side_right'}.get(id,'idle');return hero_frame(base,n,w,h)
# generate all small assets (screens and backgrounds after sprites).
for m in list(manifest):
 g=m['group'];id=m['id'].split('.',1)[1];w,h,n=m['width'],m['height'],m['frames'];fs=[];method='reference_crop';src='';review=True
 if g=='biomes':continue
 if g in ['items','tiles']:
  im,method,src=item_sprite(id,g=='tiles');fs=[im] if im is not None else []
 elif g=='pets':
  pet,anim=id.rsplit('_',1);im,method,src=pet_sprite(pet);fs=[im]
  # second frame: gentle bob or tail/body shift, explicitly draft until hand-reviewed.
  for i in range(1,n):
   f=Image.new('RGBA',(w,h));f.alpha_composite(im,(0,-1 if anim=='react' else 0));
   if anim=='idle':
    arr=np.array(f); # tiny blink only when visual detail allows, animation metadata still review-required
    if arr[:,:,3].any():arr[5:6,8:10,:3]=np.where(arr[5:6,8:10,3:4]>0,arr[5:6,8:9,:3],arr[5:6,8:10,:3]);f=Image.fromarray(arr)
   fs.append(f)
  method='reference_plus_motion_draft'
 elif g=='hero':
  for i in range(n):f,s=hero_frame(id,i,w,h);fs.append(f);src+=s+'; '
  method='reference_sequence' if id in hero_rows or id in hero_sources else 'motion_derivative'
 elif g=='faces':fs=[cut(hero_sources[id],(w,h))];src=reftext(hero_sources[id])
 elif g=='outfits':
  outfit,anim=id.rsplit('_',1);base=outfit if outfit in hero_sources else 'iron_armor';im=cut(hero_sources[base],(w,h));src=reftext(hero_sources[base]);
  if outfit in ['wood_armor','stone_armor']:im=tint(im,'#a46c39' if outfit=='wood_armor' else '#777984')
  for i in range(n):
   f=Image.new('RGBA',(w,h));f.alpha_composite(im,(0,-1 if (anim=='jump' and i in [1,2]) else 0));
   if anim=='walk':
    a=np.array(f); legs=a[16:,:,:].copy();a[16:]=0;f=Image.fromarray(a);lp=Image.fromarray(legs[:,:8]);rp=Image.fromarray(legs[:,8:]);shift=[0,-1,0,1][i%4];f.alpha_composite(lp,(shift,16));f.alpha_composite(rp,(8-shift,16));
   elif anim=='idle' and i%2: 
    # Tiny shoulder movement, head anchor remains fixed.
    a=np.array(f);body=a[10:16].copy();a[10:16]=0;f=Image.fromarray(a);f.alpha_composite(Image.fromarray(body),(0,11))
   elif anim=='mine':
    a=np.array(f);arm=a[10:18,11:16].copy();a[10:18,11:16]=0;f=Image.fromarray(a);f.alpha_composite(Image.fromarray(arm),([11,10,10,11][i%4],[10,7,13,10][i%4]));tool=cut(source['iron_pickaxe'],(8,8));tool=tool.rotate([0,40,-30,0][i%4],resample=N);f.alpha_composite(tool,(8,[9,4,12,9][i%4]))
   fs.append(f)
  method='outfit_motion_draft' if n>1 else 'reference_crop'
 elif g=='mobs':
  mob,anim=id.rsplit('_',1); centers={'creeper':54,'zombie':144,'skeleton':225,'enderman':301,'spider':400,'slime':512};ref=('initial_sprites',(centers.get(mob,876)-43,265,centers.get(mob,876)+43,356)) if mob!='villager' else ('initial_sprites',(834,899,917,984));im=cut(ref,(w,h));src=reftext(ref);fs=[]
  for i in range(n):f=Image.new('RGBA',(w,h));f.alpha_composite(im,(0,-1 if i%2 else 0));fs.append(f)
  method='reference_plus_motion_draft' if n>1 else 'reference_crop'
 elif g=='digits':
  num=int(id);pat=['111101101101111','010110010010111','111001111100111','111001111001111','101101111001001','111100111001111','111100111101111','111001010010010','111101111101111','111101111001111'][num];im=Image.new('RGBA',(w,h));d=ImageDraw.Draw(im)
  for i,p in enumerate(pat):
   if p=='1':d.rectangle((1+i%3*5,2+i//3*4,4+i%3*5,5+i//3*4),fill='#efe3ce')
  fs=[im];method='authored_pixel_mask';src='3x5 glyph grid'
 elif g=='digit_skins':
  im,method,src=item_sprite({'wood':'oak_planks','iron':'iron_ingot','gold':'gold_ingot','crystal':'rock_crystal','cherry':'cherry_planks'}.get(id,id),True);fs=[im] if im else []
 elif g in ['trophies','achievements']:
  idx=sum(ord(x) for x in id)%4;ref=source[['trophy_bronze','trophy_silver','trophy_gold','trophy_special'][idx]];im=cut(ref);d=ImageDraw.Draw(im);# distinguish by mini color motif; icons need unique hand polish
  d.rectangle((6,4,9,7),fill=hue_for(id));fs=[im];method='trophy_family_derivative';src=reftext(ref)+'; '+id
 elif g=='autotiles':
  base=id.split('_')[0];kind=id[len(base)+1:]; im,_,src=item_sprite({'grass':'grass_block','path':'path_block','moss':'moss_block'}.get(base,base),True)
  if im is None:im=ui_draw(base)
  if im:
   f=Image.new('RGBA',(16,16));f.alpha_composite(im)
   if kind!='center':
    d=ImageDraw.Draw(f);c= '#775138' if base=='grass' else '#191d2d';d.rectangle((0,0,2,15),fill=c)
    if kind in ['corner','t_junction','cross','inner_corner']:d.rectangle((0,0,15,2),fill=c)
    if kind in ['t_junction','cross']:d.rectangle((13,0,15,15),fill=c)
   fs=[f];method='autotile_draft';
 elif g=='biome_badges':
  x,y=biome_xy[id];ref=('environment',(x-42,y-43,x+42,y+43));fs=[cut(ref,opaque=True)];src=reftext(ref)
 elif g in ['ui','academy','fx']:
  # map UI and FX to actual same family source, with specific draw fallback
  alias_ui={'emerald':'emerald','bag':'chest','quests':'scroll','fishing':'fishing_rod','shovel':'iron_shovel','axe':'iron_axe','seed_reward':'wheat_seeds','chest':'chest','balance_crystal':'blue_crystal','memory_card':'chest','memory_chest':'chest','academy_book':'bookshelf','word_card':'scroll','letter_card':'scroll','reward_satchel':'chest','walk_reward':'chest','robot_goal':'chest','robot_wall':'stone_bricks','rank':'trophy_gold','academy_globe':'map','academy_teacher':'villager','villager_stall':'oak_planks','tree':'oak_sapling','fence':'oak_fence','grass_edge':'grass_block','house':'oak_door','cart_roll':'cart','cart_slow':'cart','minecart_jump':'cart','hatch':'chicken_white_spawn_egg','chicken_peck':'chicken_white','fish_swim':'cod','bee_hover':'bee_gold','wolf_tail':'wolf_gray','cat_purr':'cat_ginger','fish_feed':'fish_treat','seed_scatter':'wheat_seeds','heart_pop':'heart_full','pet_feed':'wheat_seeds','food_eat':'apple','tool_break':'wooden_pickaxe','craft_complete':'iron_ingot','trade_complete':'emerald','build_place':'grass_block','build_erase':'eraser','reward_pack':'chest','trophy_pop':'trophy_gold','quest_complete':'trophy_gold','chest_open':'chest_open','torch_flicker':'torch','pet_blink':'chicken_white','loot_popup':'emerald','block_break':'crack_3','dust':'particle','glow':'sparkle','clock_tick':'clock','academy_correct':'check','academy_hint':'help','door_open':'oak_door','sleep_zzz':'zzz','compass_turn':'compass','cloud_drift':'cloud','pattern_block':'pattern_red_square','mosaic_cell':'grass_block','mosaic_palette':'grass_block','sort_bin':'chest','count_tokens':'emerald','math_board':'panel','academy_blackboard':'panel','balance_platform':'rail_support','balance_target':'panel','clock_frame':'panel','date_sign':'sign','watchface_frame':'panel','academy':'book','travel':'cart','hunger_full':'hunger_full','hunger_empty':'hunger_empty','trophy_frame':'panel','achievement_badge':'trophy_gold','stepper_plus':'stepper_plus','stepper_minus':'stepper_minus'}
  k=alias_ui.get(id,id)
  if id=='logo':fs=[logo_ref.resize((w,h),L)];src='approved watchface logo crop';method='reference_crop'
  elif k in ui_sources:fs=[cut(ui_sources[k],(w,h))];src=reftext(ui_sources[k])
  elif k in source or k in tile_source or k in pet_sources or k.endswith('_spawn_egg'):
   im,method,src=item_sprite(k);fs=[im.resize((w,h),N)] if im else []
  elif k=='villager':ref=('initial_sprites',(834,899,917,984));fs=[cut(ref,(w,h))];src=reftext(ref)
  else:
   im=ui_draw(k,(w,h));fs=[im] if im else [];method='authored_ui_pixel_draft';src='purpose-specific pixel drawing'
  if n>1 and fs:
   base=fs[0];fs=[]
   for i in range(n):
    f=Image.new('RGBA',(w,h));f.alpha_composite(base,(0,-1 if i in (1,2) else 0));
    if id in ['sparkle','glow','torch_flicker','moon_glow']:f=ImageEnhance.Brightness(f).enhance([.72,1,1.25,1][i%4])
    if id in ['heart_pop','loot_popup','trophy_pop','quest_complete','craft_complete','trade_complete']:ImageDraw.Draw(f).point((2+i*3%13,2+i%3),fill='#f9da79')
    fs.append(f)
   method='motion_draft';src+='; derived frames'
 # fallback deliberately explicit checker, never mislabel as finished production art
 if not fs:
  im=Image.new('RGBA',(w,h));d=ImageDraw.Draw(im);d.rectangle((1,1,w-2,h-2),fill='#392c49',outline='#ba7aab');d.line((2,2,w-3,h-3),fill='#e2a2cd',width=1);d.line((w-3,2,2,h-3),fill='#e2a2cd',width=1);fs=[im];method='missing_art_marker';src='No reliable source; requires custom drawing'
 save_asset(m,fs,method,src,method!='reference_crop')
# biome backgrounds from approved visual scene snippets, generated as composited draft rather than pretending full reference artwork.
def asset(id,size=None):
 im=imgs.get(id,Image.new('RGBA',(16,16)));return im.resize(size,N) if size else im.copy()
for m in manifest:
 if m['group']!='biomes':continue
 id=m['id'].split('.')[1];b,phase=id.rsplit('_',1);x,y=biome_xy[b];ref=('environment',(x-55,y-45,x+55,y+45));scene=crop(ref).resize((212,174),N);out=Image.new('RGBA',(212,520),'#26334f' if phase=='night' else '#68bde7');
 if phase=='night':scene=ImageEnhance.Brightness(scene).enhance(.50)
 out.alpha_composite(scene,(0,196));d=ImageDraw.Draw(out)
 for i in range(7):
  xx=(i*67+19)%212; yy=30+(i*29)%130
  if phase=='night':d.rectangle((xx,yy,xx+2,yy+2),fill='#d9e8fc')
  else:d.rectangle((xx,yy,xx+20,yy+6),fill='#d3ecf2')
 ground={'snow':'snow','desert':'sand','nether':'netherrack','end':'end_stone','ocean':'sand','mine':'stone','lush':'moss_block'}.get(b,'grass_block')
 for yy in range(370,520,24):
  for xx in range(0,212,24):out.alpha_composite(asset('tile.'+(ground if yy==370 else 'stone' if b in ['mine','nether','end'] else 'dirt'),(24,24)),(xx,yy))
 if phase=='night':out=ImageEnhance.Brightness(out).enhance(.72)
 save_asset(m,[out],'reference_scene_composite',reftext(ref),True)
# Standalone landscape crops provide natural-aspect scenes for compact UI cards.
for b,(x,y) in biome_xy.items():
 for ph in ['day','night']:
  m=add_asset('scene.'+b+'_'+ph,'scenes',212,172,1)
  rf=('environment',(x-54,y-43,x+54,y+43));sc=crop(rf).resize((212,172),N)
  if ph=='night':sc=ImageEnhance.Brightness(sc).enhance(.58)
  save_asset(m,[sc],'reference_scene_crop',reftext(rf),True)
# source logo as standalone; no localized text embedded in runtime assets.
# all screens composed from sprite library; textual preview is not runtime art. Native 212x520 and separate blank layout JSON.
# Build native screen mockups and matching runtime layout descriptors (screen PNGs are previews only).
S=A/'screens';S.mkdir(exist_ok=True,parents=True);(S/'states').mkdir(exist_ok=True)
fontpath='/usr/share/fonts/truetype/dejavu/DejaVuSansCondensed-Bold.ttf'
regularpath='/usr/share/fonts/truetype/dejavu/DejaVuSansCondensed.ttf'
fontcache={}
def font(n,b=True):
 key=(n,b)
 if key not in fontcache:fontcache[key]=ImageFont.truetype(fontpath if b else regularpath,n)
 return fontcache[key]
# Clean tile crops with inadvertent top/bottom panel border using central 80% of original crop for tiles.
for id in ['stone','oak_planks','cracked_obsidian']:
 if id in tile_source:
  ref=tile_source[id];b,box=ref;x1,y1,x2,y2=box; inset=4;rf=(b,(x1+inset,y1+inset,x2-inset,y2-inset));im=cut(rf,opaque=True)
  for pref in ['item.','tile.']:
   if pref+id in manifests:save_asset(manifests[pref+id],[im],'reference_crop',reftext(rf),False)
# Remove isolated border/label strokes from sprite crops where they form small disconnected components.
# Retain intended components for particles, effects, and multi-part artwork.
for m in manifest:
 if m['group'] not in ['items','pets','hero','faces','outfits','mobs']:continue
 if m['method'] not in ['reference_crop','reference_sequence','reference_plus_motion_draft','outfit_motion_draft','motion_derivative','palette_variant','family_derivative']:continue
 p=P/m['path'];im=Image.open(p).convert('RGBA');w,h,n=m['width'],m['height'],m['frames'];out=Image.new('RGBA',im.size);changed=False
 for i in range(n):
  f=im.crop((i*w,0,(i+1)*w,h));a=np.array(f);alpha=a[:,:,3]>0
  if alpha.all():out.alpha_composite(f,(i*w,0));continue
  # only remove horizontal thin edge contamination; leave multi-part sprites alone.
  for yy in (0,h-1):
   if alpha[yy].sum()>=w*.65 and alpha[1 if yy==0 else h-2].sum()<=w*.22:
    a[yy]=0;changed=True
  out.alpha_composite(Image.fromarray(a),(i*w,0))
 if changed:p= P/m['path'];out.save(p,optimize=True);imgs[m['id']]=out.crop((0,0,w,h));m['sha256']=hashlib.sha256(p.read_bytes()).hexdigest()
# New screens cover the requested appearance and mob content without network features.
for id,title,layout,states in [('hero_customization','Hero Customization','Face, hair, outfit and armor selection',['faces','outfits','armor','preview']),('mob_book','Creature Guide','Peaceful creature encounters and portraits',['known','unknown']),('mine_hybrid','Mine Hybrid','Side view and 4x6 tile selection; shared mining state',['normal','cracked','wrong_tool']),('watch_layout_preview','TimeCraft Watchface','Original logo-led watch layout with personal scene',['day','night','customized'])]:
 screens.append(dict(id=id,phase='P3',title=title,layout=layout,states=states,reference='art/reference/02_watchface_gameplay.png',production_layout=f'art/production/screens/{id}.png',status='planned',width=212,height=520,title_key=f'screen.{id}.title'))
 loc['en'][f'screen.{id}.title']=title;loc['pl'][f'screen.{id}.title']={'hero_customization':'Wygląd bohatera','mob_book':'Księga stworzeń','mine_hybrid':'Kopalnia','watch_layout_preview':'Tarcza TimeCraft'}[id]
# Use a list of editable placements as the authoritative layout structure. Text is separate from sprites.
layouts={}; screen_records=[]
class Screen:
 def __init__(self,id,title,state):
  self.id=id;self.state=state;self.im=Image.new('RGBA',(212,520),'#1c1c2a');self.d=ImageDraw.Draw(self.im);self.nodes=[]
  self.rect((8,13,204,506),'#212031','#9a8da9',2,12)
 def rect(self,b,fill,outline=None,width=1,r=4):
  self.d.rounded_rectangle(b,radius=r,fill=fill,outline=outline,width=width)
  self.nodes.append(dict(type='rect',box=list(b),fill=fill,outline=outline,radius=r))
 def text(self,t,x,y,size=17,fill='#f4edf1',center=False,key=None,bold=True,maxw=194):
  t=str(t);f=font(size,bold)
  while self.d.textlength(t,font=f)>maxw and size>10:size-=1;f=font(size,bold)
  key=key or 'preview.'+re.sub(r'[^a-z0-9]+','_',t.lower()).strip('_')
  if key not in loc['en']:loc['en'][key]=t
  self.d.text((x,y),t,font=f,fill=fill,anchor='mt' if center else 'lt',stroke_width=0)
  self.nodes.append(dict(type='text',key=key,example=t,x=x,y=y,size=size,color=fill,align='center' if center else 'left',max_width=maxw,bold=bold))
 def sprite(self,id,x,y,w=32,h=None):
  h=h or w;self.im.alpha_composite(asset(id,(w,h)),(x,y));self.nodes.append(dict(type='sprite',asset=id,x=x,y=y,w=w,h=h))
 def head(self,title,icon='ui.home'):
  self.rect((13,31,199,79),'#333049','#a495ba',1,5);self.sprite(icon,19,43,23);self.text(title.upper(),114,46,16,center=True,maxw=145,key='screen.'+self.id+'.title')
 def bar(self,y,label,ratio=.6):
  self.text(label,18,y,13);self.rect((18,y+20,194,y+31),'#171621','#655c76',1,2);self.rect((20,y+22,20+round(172*ratio),y+29),'#8fcd4b',None,1,1)
 def button(self,label,y=438,icon='ui.confirm',color='#458c39'):
  self.rect((19,y,193,y+48),color,'#b3d590' if color=='#458c39' else '#9485af',2,5);self.sprite(icon,27,y+11,26);self.text(label,117,y+14,18,center=True,maxw=134)
 def row(self,label,y,icon=None,value=None,selected=False):
  self.rect((16,y,196,y+46),'#3a354c' if selected else '#282637','#b6a36a' if selected else '#625a77',1,4)
  if icon:self.sprite(icon,22,y+8,29)
  self.text(label,59 if icon else 23,y+10,15,maxw=126 if icon else 156)
  if value is not None:self.text(value,189,y+27,11,fill='#cdd8b7',center=False,maxw=60) if False else self.text(value,176,y+26,11,fill='#cdd8b7',center=True,maxw=40)
 def slot(self,id,x,y,z=43,num=None,active=False):
  self.rect((x,y,x+z-2,y+z-2),'#302c40','#f3c55e' if active else '#82768d',2 if active else 1,3)
  if id:self.sprite(id,x+4,y+3,z-10,z-10)
  if num is not None:self.text(str(num),x+z-9,y+z-14,11,center=True,maxw=25)
 def scene(self,biome='plains',night=False,y=84,h=172):
  # Render scene snippet from reference only; runtime foreground consists of separate sprites.
  self.sprite('scene.'+biome+('_night' if night else '_day'),16,y,180,h)
 def footer(self,label='Back'):
  self.button(label,449,'ui.back','#514660')
 def finish(self):return self.im
sample=['grass_block','stone','cobblestone','sand','oak_log','oak_planks','glass','iron_ingot','gold_ingot','diamond','apple','wheat','stick','coal','string','red_potion']
# true editable 8x12 grid; one tile per cell, no illustrative facade pasted into builder.
def house_grid(s,x,y,t=21,grid=True):
 for r in range(12):
  for c in range(8):
   id=None
   if r==11:id='grass_block'
   elif r==10:id='stone_bricks'
   elif 6<=r<=9 and 1<=c<=6:
    id='oak_door' if c==3 and r>=8 else 'glass' if r==7 and c in [2,5] else 'oak_planks'
   elif 2<=r<=5 and abs(c-3.5)<=r-1.6:id='bricks'
   elif r==5 and c in [0,7]:id='bricks'
   if grid:s.rect((x+c*t,y+r*t,x+(c+1)*t-1,y+(r+1)*t-1),'#263b53','#52687b',1,0)
   if id:s.sprite('tile.'+id,x+c*t,y+r*t,t)
# Preferred logo-led watchface: same time/date, scenic home, hero, pet, health-as-battery and play button layout.
def watch(s,night=False,aod=False):
 s.im=Image.new('RGBA',(212,520),'#121722');s.d=ImageDraw.Draw(s.im);s.nodes=[]
 if aod:
  s.text('12:48',106,200,43,center=True);s.text('THU 10 DEC',106,258,16,center=True);return
 s.sprite('biome.plains_'+('night' if night else 'day'),0,0,212,520)
 s.sprite('ui.logo',23,46,166,43)
 s.rect((15,99,197,174),'#342e3a','#bca589',2,5)
 # actual editable digits, textured on dark frame; runtime may swap digit skins.
 for i,ch in enumerate('1248'):
  if i==2:s.text(':',106,119,38,center=True,fill='#e8dfc7')
  s.sprite('digit.'+ch,24+i*40+(8 if i>=2 else 0),113,32,48)
 s.rect((43,178,169,208),'#6b472f','#c8965c',2,3);s.text('THU 10 DEC',106,184,15,center=True,maxw=117)
 house_grid(s,74,210,12,False);s.sprite('hero.front',23,291,48,72);s.sprite('item.wolf_gray',75,323,44)
 s.rect((15,371,197,410),'#493328','#977052',2,4)
 for i in range(5):s.sprite('ui.heart_full' if i<4 else 'ui.heart_empty',31+i*30,377,24)
 s.rect((15,414,197,446),'#342d31','#977052',1,3);s.sprite('ui.steps',23,419,20);s.text('6 482',66,421,14,center=True);s.sprite('ui.battery',122,419,20);s.text('82%',168,421,14,center=True)
 s.button('PLAY',452,'ui.play')
# Screen-specific layout with approved UI assets; no network, competitive or real-money elements.
def make_screen(rec,state):
 id=rec['id'];title=rec['title'];s=Screen(id,title,state)
 if id.startswith('watch_'):
  watch(s,night=id=='watch_night' or state=='night',aod=id=='watch_aod');return s
 icon='ui.settings' if id.startswith('parent') else 'ui.academy' if id.startswith('academy') else 'ui.pickaxe' if 'mine' in id else 'ui.home'
 s.head(title,icon)
 if id in ['hub','world','academy','appearance','hero_customization','mob_book']:
  if id=='hub':
   s.scene(y=85,h=126); choices=[('Mine','ui.pickaxe'),('Workshop','ui.workshop'),('Bag','ui.bag'),('Shop','ui.market'),('Pets','ui.friends'),('Build','ui.build'),('Book','ui.book'),('Quests','ui.quests'),('Trophies','ui.trophy'),('Travel','ui.travel'),('Academy','ui.academy'),('Walk','ui.steps')]; y0=220; z=61; n=6
  elif id=='academy':choices=[('Numbers','academy.count_tokens'),('Clock','academy.analog_clock_face'),('Reading','academy.word_card'),('Patterns','academy.pattern_block'),('Memory','academy.memory_card'),('Robot','academy.robot'),('Sort','academy.sort_bin'),('Mosaic','academy.mosaic_cell'),('Balance','academy.balance_crystal')];y0=100;z=60;n=9
  elif id=='world':choices=[(x['name'],'badge.'+k) for k,x in catalog['biomes'].items()];y0=100;z=65;n=9
  elif id=='hero_customization':choices=[('Face','face.happy'),('Hair','face.blonde_hair_light_skin'),('Outfit','outfit.casual_explorer_a_idle'),('Armor','outfit.netherite_armor_idle'),('Winter','outfit.winter_idle'),('Miner','outfit.miner_idle')];y0=100;z=72;n=6
  elif id=='mob_book':choices=[(x['id'].title(),'mob.'+x['id']+'_portrait') for x in catalog['mobs']];y0=100;z=65;n=9
  else:choices=[('Hero','hero.front'),('Pet','item.chicken_white'),('Home','tile.oak_planks'),('Digits','digit_skin.diamond'),('Biome','badge.plains'),('Trophy','trophy.mission_first_mine')];y0=100;z=70;n=6
  for i,(l,a) in enumerate(choices[:n]):
   x=19+i%3*59;y=y0+i//3*(z+6);s.rect((x,y,x+54,y+z),'#363044','#8c789c',1,3);s.sprite(a,x+10,y+5,34);s.text(l,x+27,y+40,11,center=True,maxw=51)
  if id=='hub':s.text('1 / 2',106,418,15,center=True);s.footer()
  else:s.footer()
 elif id in ['mine','mine_hybrid','motion_mine']:
  s.text('Depth: 18 m',106,86,13,center=True);s.sprite('ui.emerald',18,106,17);s.text('123',41,107,13)
  # Hybrid: side scene preview (hero uses selected tool) plus actual 4x6 grid shared state.
  if id=='mine_hybrid':
   s.scene('mine',y=126,h=111);s.sprite('hero.mine',38,154,32,48);s.sprite('tile.diamond_ore',128,173,32);y0=243;z=39;rows=4
  else:y0=130;z=45;rows=6
  types=['stone','coal_ore','cobblestone','gold_ore','stone','dirt','iron_ore','diamond_ore','gravel','stone','copper_ore','stone','dirt','stone','emerald_ore','stone','coal_ore','stone','dirt','cobblestone','stone','iron_ore','stone','dirt']
  for i in range(rows*4):
   x=16+(i%4)*z;y=y0+(i//4)*z;s.sprite('tile.'+types[i],x,y,z-2); 
   if i==6:s.rect((x,y,x+z-2,y+z-2),None,'#f3d16b',2,0)
  if state=='cracked':s.sprite('ui.crack_2',16+2*z,y0+z,z-2)
  for i,t in enumerate(['wooden_pickaxe','iron_shovel','stone_axe','ui.hand']):s.slot(t if t.startswith('ui.') else 'item.'+t,16+i*45,408,44,active=i==0)
  s.text('Choose the right tool' if state not in ['wrong_tool','broken_tool'] else 'Choose another tool',106,465,13,center=True)
 elif id in ['inventory','market_buy','market_sell','book','food']:
  market=id.startswith('market');
  if market:
   s.scene(y=88,h=100);s.sprite('mob.villager_portrait',78,114,52);s.text('BUY  /  SELL',106,194,16,center=True);y0=222
  else:y0=100;s.text('ALL  /  BLOCKS  /  ITEMS',106,87,12,center=True)
  things=sample if id!='food' else ['apple','carrot','bread','melon_slice','cooked_beef','cooked_chicken','pumpkin','cookie','cake_slice','sweet_berries','honey','potato']
  for i,t in enumerate(things[:12 if market else 16]):s.slot('item.'+t,16+i%4*45,y0+i//4*45,44,num=(i*7+3)%64,active=i==0)
  s.text('1 / 4',106,410 if not market else 366,14,center=True);s.button('Sell' if id=='market_sell' else 'Buy' if market else 'Back',449,'ui.emerald' if market else 'ui.back')
 elif id in ['craft','repair']:
  s.text('Iron Pickaxe',106,100,19,center=True); pattern=['iron_ingot']*3+[None,'stick',None,None,'stick',None]
  for i,t in enumerate(pattern):s.slot('item.'+t if t else None,34+i%3*48,142+i//3*48,47)
  s.sprite('ui.next',90,295,31);s.slot('item.iron_pickaxe',80,329,52,active=True);s.text('3 iron + 2 sticks',106,393,14,center=True);s.button('Repair' if id=='repair' else 'Craft',449,'ui.workshop')
 elif id in ['friends','habitat','aquarium','pet','hatch']:
  if id in ['friends','habitat']:
   for i,a in enumerate(['chicken_white','wolf_gray','cat_ginger','axolotl_pink','bee_gold','sheep_white']):s.row(items[a]['name'],99+i*55,'item.'+a)
   s.footer()
  else:
   s.scene('ocean' if id=='aquarium' else 'plains',y=102,h=215);a='axolotl_pink' if id=='aquarium' else 'chicken_white_spawn_egg' if id=='hatch' else 'chicken_white';s.sprite('item.'+a,72,194,72)
   s.text(items[a]['name'],106,327,18,center=True)
   for i in range(5):s.sprite('ui.heart_full' if i<4 else 'ui.heart_empty',32+i*31,357,23)
   s.button('Hatch' if id=='hatch' else 'Feed',449,'item.wheat_seeds')
 elif id in ['build','build_zoom','build_preview']:
  s.text('HOUSE  /  8 × 12',106,90,14,center=True);house_grid(s,22,121,21)
  for i,a in enumerate(['grass_block','oak_planks','stone_bricks','bricks','glass']):s.slot('tile.'+a,16+i*36,386,35,active=i==1)
  s.button('Save',449,'ui.confirm');s.text('Erase   •   Undo',106,429,13,center=True)
 elif id in ['travel','travel_result']:
  s.scene('mine',y=91,h=287);s.sprite('ui.cart',38,259,59);s.sprite('hero.front',49,231,32,48)
  for i in range(4):s.sprite('item.emerald',110+i%2*37,148+i//2*45,23)
  for i in range(5):s.sprite('ui.rail',16+i*36,317,36)
  s.text('Collected: 6' if state!='slow' else 'Slow down',106,392,17,center=True);s.button('Jump' if id=='travel' else 'Back',449,'ui.next')
 elif id=='steps':
  s.scene('forest',y=99,h=174);s.sprite('hero.walk',45,183,40,60);s.sprite('item.wolf_gray',98,216,40);s.sprite('ui.steps',35,291,34);s.text('6 482 steps',121,302,19,center=True);s.text('Explorer Walk',106,345,18,center=True)
  for i,a in enumerate(['wheat_seeds','apple','oak_log']):s.slot('item.'+a,27+i*54,380,48,num=3)
  s.footer()
 elif id in ['quests','quest_detail','quest_reward','mission_trophies','achievements']:
  if id in ['mission_trophies','achievements','quest_reward']:
   ids=[m['id'] for m in manifest if m['group']==('achievements' if id=='achievements' else 'trophies')];s.sprite(ids[0],68,112,76)
   for i,a in enumerate(ids[1:9]):s.slot(a,24+i%3*56,210+i//3*56,52)
   s.footer()
  else:
   for i,(l,a) in enumerate([('Collect wood','oak_log'),('Mine stone','stone'),('Feed a pet','wheat_seeds')]):
    y=101+i*105;s.rect((17,y,195,y+90),'#302c41','#81738f',1,4);s.sprite('item.'+a,24,y+12,36);s.text(l,66,y+13,15,maxw=121);s.bar(y+46,'3 / 5',.6)
   s.button('Choose task',449,'ui.quests')
 elif id in ['chest','loot','book_detail','summary']:
  a='item.chest' if id=='chest' else 'item.diamond';s.sprite(a,47,114,118);s.text('Traveler Chest' if id=='chest' else 'New discovery',106,259,18,center=True)
  for i,a in enumerate(['diamond','gold_ingot','emerald']):s.slot('item.'+a,27+i*54,305,48,num=1+i)
  if id=='summary':s.text('All treasures are saved.',106,378,13,center=True)
  s.button('Open' if id=='chest' else 'Done',449)
 elif id=='cooldown':
  s.scene('forest',y=92,h=240);s.sprite('hero.idle',54,239,40,60);s.sprite('item.wolf_gray',103,266,40)
  s.text('Take a break',106,346,22,center=True);s.text('37 minutes left',106,378,17,center=True);s.text('Play again at 15:20',106,410,15,center=True);s.footer()
 elif id.startswith('parent'):
  if 'pin' in id:
   s.text('Enter PIN',106,104,20,center=True);s.text('• • • •',106,148,30,center=True)
   for i,k in enumerate('1234567890'):
    x=25+(i%3)*55;y=196+(i//3)*51;s.rect((x,y,x+49,y+44),'#40384f','#9b8dad',1,4);s.text(k,x+25,y+12,22,center=True)
   s.footer()
  else:
   rows={'parent_limits':[('Play time','5 min'),('Cooldown','55 min'),('Daily limit','Off')],'parent_quiet':[('Quiet hours','On'),('Start','19:00'),('End','08:00')],'parent_modules':[('Explorer','On'),('Workshop','On'),('Friends','On'),('Builder','Off'),('Traveler','Off')],'parent_locale':[('English','EN'),('Polski','PL')],'parent_motion':[('Motion controls','Off'),('Calibration','Ready')],'parent':[('Play time','5 min'),('Cooldown','55 min'),('Manual lock','Off'),('Chapters','3 / 5'),('Language','EN'),('Walk rewards','On')]}.get(id,[('Settings','On')])
   for i,(l,v) in enumerate(rows):s.row(l,100+i*55,'ui.settings',v)
   s.footer('Save')
 elif id.startswith('academy_'):
  mode=id[8:];s.text('3 / 5',106,91,14,center=True);s.bar(110,'Progress',.6)
  if mode=='count':
   s.text('12 + 7 = ?',106,182,32,center=True);choices=['17','18','19','20']
  elif mode=='clock':s.sprite('academy.analog_clock_face',51,160,110);s.text('What time is it?',106,284,17,center=True);choices=['3:00','6:30','4:15']
  elif mode=='read':s.sprite('item.cat_ginger',70,169,72);s.text('Choose the word',106,263,18,center=True);choices=['CAT','DOG','TREE']
  elif mode=='patterns':
   for i,a in enumerate(['pattern_red_square','pattern_blue_triangle','pattern_red_square','pattern_blue_triangle']):s.sprite('academy.'+a,17+i*45,178,42)
   s.text('What comes next?',106,242,17,center=True);choices=['Square','Triangle','Circle']
  elif mode in ['memory','robot','mosaic','sort']:
   a='academy.memory_chest' if mode=='memory' else 'academy.robot' if mode=='robot' else 'tile.grass_block' if mode=='mosaic' else 'item.iron_pickaxe'
   for i in range(9):s.slot(a,32+i%3*49,164+i//3*49,48,active=i==4)
   choices=['Next','Hint']
  else:s.sprite('academy.balance_crystal',72,176,68);s.text('Balance the crystal',106,264,16,center=True);choices=['Left','Right']
  for i,k in enumerate(choices):
   x=19+i%2*90;y=325+i//2*48;s.rect((x,y,x+84,y+43),'#54436c','#a18bbd',1,4);s.text(k,x+42,y+12,17,center=True,maxw=80)
  s.footer('Back')
 elif id in ['fishing','motion_feed','compass']:
  s.scene('ocean' if id=='fishing' else 'forest',y=96,h=238);s.sprite('item.fishing_rod' if id=='fishing' else 'item.wheat_seeds' if id=='motion_feed' else 'item.compass',68,190,76);s.text('Move gently or tap',106,350,17,center=True);s.button('Continue',449)
 else:
  s.sprite('ui.info',76,160,60);s.text(title,106,251,20,center=True);s.button('Back',449,'ui.back')
 # state is a layout/preview hint, not a fully implemented behavior. Keep overlays readable.
 if state in ['error','unsupported','missing','missing_food','manual_lock','daily_lock','quiet','disabled','empty','unknown','locked','broken_tool','wrong_tool','slow','hint'] and id not in ['watch_day','watch_night','watch_layout_preview','watch_aod']:
  s.rect((18,82,194,101),'#422d40','#a3869c',1,2);s.text(state.replace('_',' ').title(),106,84,12,center=True)
 return s
for rec in screens:
 id=rec['id'];layouts[id]={};
 for j,state in enumerate(rec['states']):
  s=make_screen(rec,state);p=S/'states'/id/(state+'.png');p.parent.mkdir(parents=True,exist_ok=True);s.finish().save(p,optimize=True);layouts[id][state]={'preview':str(p.relative_to(P)),'width':212,'height':520,'nodes':s.nodes,'status':'composed_layout_draft'}
  if state==next((x for x in ['normal','owned','summary','ready','active','available','question','known','day','cooldown','entry','edit','faces'] if x in rec['states']),rec['states'][0]):shutil.copy2(p,P/rec['production_layout'])
 rec['status']='composed_layout_draft';rec['layout_definition']='content/screen_layouts.json#'+id;rec['preview_states']=len(rec['states'])
# preserve the exact preferred watchface crop as a reference only (source contains Polish example text).
ref=Image.open(P/'art/reference/02_watchface_gameplay.png').convert('RGB');ref.crop((31,27,294,739)).save(P/'art/screen-reference/preferred_logo_watchface.png')
# Runtime atlas for all non-screen assets. Large backgrounds remain standalone; strip animation coordinates per frame.
AT=A/'atlases';AT.mkdir(exist_ok=True);atlas_index={}
for group,rows in __import__('itertools').groupby(sorted(manifest,key=lambda x:(x['group'],x['id'])),key=lambda x:x['group']):
 rows=list(rows)
 if group=='biomes':continue
 # pages packed in rows on a 512x512 canvas, no scaled art, 1px gutter.
 page=0;x=y=1;line=0;atlas=Image.new('RGBA',(512,512));dirty=False
 def flush():
  if dirty:atlas.save(AT/f'{group}_{page:02}.png',optimize=True)
 for m in rows:
  im=Image.open(P/m['path']).convert('RGBA');w,h=im.size
  if x+w+1>512:x=1;y+=line+2;line=0
  if y+h+1>512:flush();page+=1;atlas=Image.new('RGBA',(512,512));x=y=1;line=0;dirty=False
  atlas.alpha_composite(im,(x,y));dirty=True;atlas_index[m['id']]={'file':f'art/production/atlases/{group}_{page:02}.png','rect':[x,y,w,h],'frames':[[x+i*m['width'],y,m['width'],m['height']] for i in range(m['frames'])]};x+=w+2;line=max(line,h)
 flush()
# Persist manifests and English-only technical schema; localization strings are kept separate.
def dump(p,data):p.write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n')
def csv_out(p,rows):
 cols=list(dict.fromkeys(k for r in rows for k in r));
 with p.open('w',newline='',encoding='utf-8') as f:
  wr=csv.DictWriter(f,fieldnames=cols);wr.writeheader();wr.writerows({k:json.dumps(v,ensure_ascii=False) if isinstance(v,(list,dict)) else v for k,v in r.items()} for r in rows)
# Supplement English strings with Polish values for new preview keys where meaningful; no fake translations.
plmap={'Back':'Wróć','Save':'Zapisz','Play':'Graj','PLAY':'GRAJ','Take a break':'Odpoczynek','37 minutes left':'Jeszcze 37 minut','Play again at 15:20':'Zagraj o 15:20','Choose the right tool':'Wybierz właściwe narzędzie','Choose another tool':'Wybierz inne narzędzie','Buy':'Kup','Sell':'Sprzedaj','Craft':'Stwórz','Repair':'Napraw','Feed':'Nakarm','Hatch':'Wykluj','Done':'Gotowe','Open':'Otwórz','Jump':'Skocz','Next':'Dalej','Hint':'Podpowiedź','Enter PIN':'Wpisz PIN','Play time':'Czas gry','Cooldown':'Przerwa','Daily limit':'Limit dzienny','Manual lock':'Blokada','Chapters':'Rozdziały','Language':'Język','Walk rewards':'Nagrody za spacer','Explorer Walk':'Spacer odkrywcy','Collected: 6':'Zdobyto: 6','All treasures are saved.':'Skarby są zapisane.','What comes next?':'Co będzie dalej?','Choose the word':'Wybierz słowo','What time is it?':'Która godzina?'}
plmap.update({'3 iron + 2 sticks':'3 sztabki + 2 patyki','6 482 steps':'6 482 kroki','ALL  /  BLOCKS  /  ITEMS':'WSZYSTKO / BLOKI / RZECZY','Armor':'Zbroja','Bag':'Plecak','Balance':'Równowaga','Balance the crystal':'Utrzymaj kryształ','Biome':'Biom','Broken Tool':'Zużyte narzędzie','Build':'Buduj','Builder':'Budowniczy','BUY  /  SELL':'KUP / SPRZEDAJ','Calibration':'Kalibracja','CAT':'KOT','Choose task':'Wybierz zadanie','Circle':'Koło','Clock':'Zegar','Collect wood':'Zbierz drewno','Confirmation':'Potwierdzenie','Continue':'Dalej','Daily Lock':'Limit dzienny','Depth: 18 m':'Głębokość: 18 m','Desert':'Pustynia','Digits':'Cyfry','Disabled':'Wyłączone','DOG':'PIES','Empty':'Pusto','End':'End','Erase   •   Undo':'Usuń • Cofnij','Error':'Błąd','Explorer':'Odkrywca','Face':'Twarz','Feed a pet':'Nakarm zwierzaka','Forest':'Las','Friends':'Przyjaciele','Hair':'Włosy','Hero':'Bohater','Home':'Dom','HOUSE  /  8 × 12':'DOM / 8 × 12','Iron Pickaxe':'Żelazny kilof','Jungle':'Dżungla','Left':'Lewo','Locked':'Zablokowane','Lush Caves':'Bujne jaskinie','Manual Lock':'Blokada ręczna','Memory':'Pamięć','Mine':'Kopalnia','Mine stone':'Wydobądź kamień','Miner':'Górnik','Missing':'Brakuje','Missing Food':'Brak jedzenia','Mosaic':'Mozaika','Motion controls':'Sterowanie ruchem','Move gently or tap':'Porusz delikatnie lub dotknij','New discovery':'Nowe odkrycie','Numbers':'Liczby','Ocean':'Ocean','Off':'Wył.','On':'Wł.','Outfit':'Strój','Patterns':'Wzory','Pet':'Zwierzak','Pets':'Zwierzaki','Plains':'Równiny','Progress':'Postęp','Quiet':'Cisza','Quiet hours':'Godziny ciszy','Reading':'Czytanie','Ready':'Gotowe','Right':'Prawo','Robot':'Robot','Shop':'Sklep','Skeleton':'Szkielet','Slime':'Szlam','Slow':'Wolno','Slow down':'Zwolnienie','Snowy Taiga':'Śnieżna tajga','Sort':'Sortowanie','Spider':'Pająk','Square':'Kwadrat','Start':'Początek','Stone Caverns':'Kamienne jaskinie','Storage Error':'Błąd zapisu','THU 10 DEC':'CZW 10 GRU','Traveler':'Podróżnik','Traveler Chest':'Skrzynia Podróżnika','TREE':'DRZEWO','Triangle':'Trójkąt','Trophy':'Puchar','Unknown':'Nieznane','Unsupported':'Niedostępne','Villager':'Osadnik','Winter':'Zima','Workshop':'Warsztat','Wrong Tool':'Niewłaściwe narzędzie','Cherry Grove':'Wiśniowy gaj','Creeper':'Creeper','Enderman':'Enderman','Zombie':'Zombie','English':'English','Polski':'Polski'})
for k,v in loc['en'].items():
 if not k.startswith('preview.') or k in loc['pl']:continue
 if v in plmap:loc['pl'][k]=plmap[v]
 elif not re.search('[a-zA-Z]',v) or v in ['EN','PL','5 min','55 min']:loc['pl'][k]=v
 else:
  iid=k.removeprefix('preview.');match=loc['pl'].get('item.'+iid+'.name')
  if match:loc['pl'][k]=match

# Fix duplicate recipe IDs if newly added content already existed. Preserve original record first.
seen=set();catalog['recipes']=[r for r in catalog['recipes'] if not (r['id'] in seen or seen.add(r['id']))];catalog['schema_version']=2
catalog['notes']+=['Revision 1.3 adds art-board content, food, cosmetic gear and optional peaceful creature encounters. New prices, recipes and unlock balance remain provisional.','All creatures are non-damaging. No fighting, hunting pets, online trade, ranking, multiplayer, or coin currency. Emeralds are the sole currency.','Production screen previews are non-interactive layout drafts; runtime draws localized text separately.']
for l,data in loc.items():dump(P/'locales'/f'{l}.json',data)
dump(C/'catalog.json',catalog);csv_out(C/'catalog.csv',catalog['items']);dump(C/'assets_manifest.json',manifest);csv_out(C/'assets_manifest.csv',manifest);dump(C/'screens_manifest.json',screens);csv_out(C/'screens_manifest.csv',screens);dump(C/'screen_layouts.json',layouts);dump(C/'atlas_index.json',atlas_index)
refs=json.loads((C/'reference_manifest.json').read_text())
for p in sorted(B.glob('*.png')):refs.append({'file':str(p.relative_to(P)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'status':'historical_reference' if p.stem.endswith('_original') else 'visual_reference_not_runtime_atlas'})
dump(C/'reference_manifest.json',refs)
# Validation: structural coverage versus artwork readiness. Do not equate these metrics.
issues=[];missing=[];dim=[];markers=[];blank=[];same_frames=[];dupes=collections.defaultdict(list)
for m in manifest:
 p=P/m['path'];
 if not p.exists():missing.append(m['id']);continue
 im=Image.open(p).convert('RGBA');
 if im.size!=(m['width']*m['frames'],m['height']):dim.append(m['id'])
 if m['method']=='missing_art_marker':markers.append(m['id'])
 if not im.getbbox():blank.append(m['id'])
 if m['frames']>1:
  hashes={hashlib.sha256(im.crop((i*m['width'],0,(i+1)*m['width'],m['height'])).tobytes()).hexdigest() for i in range(m['frames'])}
  if len(hashes)<2:same_frames.append(m['id'])
 dupes[m['sha256']].append(m['id'])
ids=set(items);asset_ids={m['id'] for m in manifest};referenced_missing=[]
for r in catalog['recipes']:
 for x in list(r['inputs'])+[r['output']]+([r['consume_tool']] if r.get('consume_tool') else []):
  if x not in ids and x!='wallet':referenced_missing.append(x)
for pet in catalog['pets']:
 for x in [pet['id'],pet['egg_id']]+pet['food_ids']+([pet['product_id']] if pet.get('product_id') else []):
  if x not in ids:referenced_missing.append(x)
missing_items=[i for i in ids if 'item.'+i not in asset_ids];bad_screen=[]
for rec in screens:
 for st in rec['states']:
  p=P/layouts[rec['id']][st]['preview'];
  if not p.exists() or Image.open(p).size!=(212,520):bad_screen.append(rec['id']+':'+st)
report={'release':'1.3','original_catalog_items':len(original_items),'catalog_items':len(ids),'original_manifest_entries':len(original_ids),'asset_entries':len(manifest),'missing_original_asset_ids':sorted(original_ids-asset_ids),'missing_original_catalog_ids':sorted(original_items-ids),'missing_original_screens':sorted(original_screens-{r['id'] for r in screens}),'missing_files':missing,'wrong_dimensions':dim,'blank_files':blank,'missing_catalog_icons':missing_items,'broken_recipe_pet_references':sorted(set(referenced_missing)),'screen_count':len(screens),'screen_state_count':sum(len(s['states']) for s in screens),'invalid_screen_previews':bad_screen,'method_counts':dict(collections.Counter(m['method'] for m in manifest)),'unresolved_art_marker_count':len(markers),'unresolved_art_markers':markers,'static_animation_strip_count':len(same_frames),'static_animation_strips':same_frames,'duplicate_content_groups':sum(len(x)>1 for x in dupes.values()),'atlas_pages':len(list(AT.glob('*.png'))),'structural_validation_passed':not any([missing,dim,missing_items,referenced_missing,bad_screen,original_ids-asset_ids]),'visual_quality_approved':False,'device_tested':False,'pl_missing_preview_keys':sorted(set(loc['en'])-set(loc['pl']))}
dump(P/'validation.json',report)
# Every review row records the exact reason for its status.
review=[{'id':m['id'],'method':m['method'],'path':m['path'],'source':m['source'],'review_required':True,'priority':'redraw' if m['method']=='missing_art_marker' else 'animation' if m['id'] in same_frames or 'motion' in m['method'] else 'visual_check'} for m in manifest];csv_out(C/'art_review_queue.csv',review)
# Additional content descriptions in the English source docs; no claim of finished production-grade art.
(P/'docs/PRODUCTION_ASSETS.md').write_text(f'''# TimeCraft — production asset working pack 1.3\n\n## Scope and provenance\nThis package extends v1.2 without removing any old IDs. The source boards are preserved under `art/reference/production_boards/`. The preferred logo-led watchface is retained at `art/screen-reference/preferred_logo_watchface.png`.\n\n- {len(ids)} catalog records; {len(manifest)} asset manifest rows; {len(screens)} screen previews and {report['screen_state_count']} states.\n- Runtime-format files are PNG/RGBA, actual dimensions listed in the manifest. Animation frames run horizontally. Atlases are lossless 512x512 pages, with a 1px margin and coordinates in `content/atlas_index.json`.\n- Reference crops are sampled from irregular rendered illustrations, not authored pixel-perfect source sprites. Palette/family variants, motion strips and composites require review. Missing artwork has a visible magenta X marker, never a hidden substitute.\n- The screen previews are composed at 212x520, not screenshots of a running watchface. They are illustrative, contain English example text, and are not runtime textures. Layout nodes define sprite placements, rectangles and separately localizable text. A full localization pass and functional layout implementation are required.\n- The review queue gives a per-asset source and priority. Do not ship review-required assets without checking silhouettes, pixel grids, palette, animation timing, correct shapes and licensing. No firmware or real-device testing has been done.\n\n## New content decisions\n- Ten paired log/stem and plank families; added ore and building variants, stairs/slabs, Ancient Debris and Netherite gear. Six gear tiers (wood/stone/iron/gold/diamond/netherite); swords and armor are cosmetic only. Added raw/cooked beef, pork and chicken, fish, melon/pumpkin dishes, fruit and treats. No killing animals; meat is bought from the villager or prepared in the workshop. Mutton excluded as requested.\n- Creeper, zombie, skeleton, enderman, spider and slime are non-damaging encounters or obstacles; villager is an offline buy/sell merchant. No internet, combat, account, competition or gold-coin economy.\n- All nine Academy activities, Explorer Walk, gesture alternatives, and parental controls stay in scope.\n- Mine hybrid layout combines an animated side view and the same tile-based domain state. The original full 4x6 mine is retained; the compact hybrid preview shows fewer visible rows, with paging/scrolling to be implemented.\n- Building uses individually placed tile IDs on the 8x12 grid, not a baked illustration.\n- New content balance and unlock flags are provisional, not validated. End-like assets are optional expansion art, not a required new chapter.\n\n## Files\n- `content/catalog.json` / `catalog.csv`: full technical content.\n- `content/assets_manifest.json` / `assets_manifest.csv`: all asset IDs, file paths, sizes, sources, methods, hashes.\n- `content/atlas_index.json`: atlas rectangles and frame coordinates.\n- `content/screen_layouts.json`: all layout-state nodes.\n- `content/art_review_queue.csv`: visual review backlog.\n- `validation.json`: structural checks and remaining blockers.\n\nThis is a structurally populated working asset pack, not a final approved production library.\n''')
for doc,tail in [('GAME_DESIGN.md','\n\n## Revision 1.3 addendum\nSee `PRODUCTION_ASSETS.md` for added content and binding art decisions. Existing peaceful rules, emerald economy, cooldown and offline mode remain authoritative.\n'),('ART_BIBLE.md','\n\n## Revision 1.3\nThe latest production-board references and preferred logo-led watchface are retained. The PNG library is a reviewable working draft; see `PRODUCTION_ASSETS.md` and `art_review_queue.csv`. Do not treat board labels or game preview text as localized runtime assets.\n'),('SCREEN_SPEC.md','\n\n## Revision 1.3\nSee `content/screen_layouts.json` and `screens_manifest.json` for the native-sized layout previews, including all Academy games, Explorer Walk, hybrid mine, hero customization, and peaceful creature guide. The original game rules override any contradictory labels in reference artwork.\n')]:
 p=P/'docs'/doc;p.write_text(p.read_text()+tail)
# refresh human catalogue for all entries, preserving full data as JSON and CSV.
lines=['# TimeCraft Content Catalog — 1.3','',f'{len(ids)} records. All identifiers and technical fields are English. Localized text is in `locales/`.','']
for kind in sorted({i['kind'] for i in items.values()}):
 lines+=['## '+kind.replace('_',' ').title(),'','| ID | English name | Biome | Source |','|---|---|---|---|']+[f"| `{i['id']}` | {i['name']} | {i['biome']} | {i['source']} |" for i in items.values() if i['kind']==kind]+['']
lines+=['## Recipes','']+[f"- `{r['id']}`: {r['inputs']} -> {r['qty']} × `{r['output']}`" for r in catalog['recipes']]+['','## Pets and diets','']+[f"- `{p['id']}`: {', '.join(p['food_ids'])}; habitat `{p['habitat']}`; egg `{p['egg_id']}`" for p in catalog['pets']]+['','## Mission trophies','']+[f"- `{m['id']}`: {m.get('title','')} — {m['reward']}" for m in catalog['missions']]
(P/'docs/CONTENT_CATALOG.md').write_text('\n'.join(lines)+'\n')
(P/'README.md').write_text(f'''# TimeCraft 1.3 — Design and Asset Working Pack\n\nOpen `gallery.html` locally to inspect every sprite and screen. The project includes the complete English v1.2 design documents, updated catalog, original and revised visual references, individual PNG assets, atlas pages, and screen layout drafts.\n\nCatalog: {len(ids)} | Asset rows: {len(manifest)} | Screen previews: {len(screens)} | States: {report['screen_state_count']}\n\n**Structural validation is not art approval.** {len(markers)} assets are explicit missing-art markers; {len(same_frames)} animation strips have no frame difference. All remaining files still require pixel-level visual QA, and no device tests have been performed. See `validation.json` and `docs/PRODUCTION_ASSETS.md`.\n\nAll file names and identifiers are English. PL and EN are separate dictionaries. English-only preview keys lacking a Polish translation are enumerated in `validation.json`.\n''')
# English gallery: embedded manifests, lazy thumbnails, exact-size screen previews, visible QA filters.
import html
G=P/'gallery.html';
G.write_text('''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>TimeCraft 1.3 — Asset Library</title><style>body{background:#171723;color:#eeeaf3;font:15px system-ui;margin:0;padding:24px}h1{color:#8ed8eb;margin-bottom:6px}a{color:#a7dcee}button,select,input{font:inherit;background:#302a40;color:#eee;border:1px solid #827491;border-radius:6px;padding:8px}header{position:sticky;top:0;background:#171723;padding:12px 0;z-index:2}nav{display:flex;gap:8px;flex-wrap:wrap}#grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(145px,1fr));gap:10px;margin-top:16px}.card{background:#282638;border:1px solid #4f455f;border-radius:8px;padding:9px;overflow-wrap:anywhere;display:flex;flex-direction:column;align-items:center;text-align:center;gap:7px}.card img{image-rendering:pixelated;max-width:100%;object-fit:contain;object-position:center;background:#191924}.card small{color:#b6adcb}.card .warn{color:#f4a8d1}#grid.screens{grid-template-columns:repeat(auto-fill,minmax(225px,1fr))}#grid.boards{grid-template-columns:repeat(auto-fill,minmax(420px,1fr))}#grid.boards img{image-rendering:auto}#grid.screens img{width:212px;height:520px}#summary{color:#c3b9d1}</style><h1>TimeCraft — Asset Library</h1><p>Working pack 1.3 · PNG sprites, atlas coordinates, native-size screen previews and original visual references. Review-required files are not final art.</p><p><a href="validation.json">Validation report</a> · <a href="content/art_review_queue.csv">Review queue</a> · <a href="docs/PRODUCTION_ASSETS.md">Production notes</a></p><header><nav><button onclick="mode='assets';render()">Assets</button><button onclick="mode='screens';render()">Screens & states</button><button onclick="mode='boards';render()">Reference boards</button><input id="q" placeholder="Search ID" oninput="render()"><select id="g" onchange="render()"><option value="">All groups</option></select><select id="m" onchange="render()"><option value="">All methods</option></select></nav><div id="summary"></div></header><main id="grid"></main><script>'''+ 'const assets='+json.dumps(manifest,ensure_ascii=False)+';const screens='+json.dumps([{'id':r['id']+' / '+st,'path':layouts[r['id']][st]['preview'],'group':'screens','method':'layout_draft','width':212,'height':520,'frames':1} for r in screens for st in r['states']],ensure_ascii=False)+';const boards='+json.dumps([{'id':Path(r['file']).stem,'path':r['file'],'group':'boards','method':r['status'],'width':420,'height':320,'frames':1} for r in refs],ensure_ascii=False)+''';let mode='assets';for(let x of [...new Set(assets.map(a=>a.group))].sort())g.add(new Option(x,x));for(let x of [...new Set(assets.map(a=>a.method))].sort())m.add(new Option(x,x));function render(){let list=mode==='assets'?assets:mode==='screens'?screens:boards;let qv=q.value.toLowerCase();list=list.filter(a=>a.id.toLowerCase().includes(qv)&&(mode!=='assets'||(!g.value||g.value===a.group)&&(!m.value||m.value===a.method)));grid.className=mode;grid.innerHTML='';summary.textContent=list.length+' entries';let frag=document.createDocumentFragment();for(let a of list){let e=document.createElement('article');e.className='card';let img=document.createElement('img');img.src=a.path;img.loading='lazy';img.alt=a.id;if(mode==='assets'){img.style.width=Math.min(192,a.width*a.frames*4)+'px';img.style.maxHeight='148px'}let link=document.createElement('a');link.href=a.path;link.textContent=a.id;let sm=document.createElement('small');sm.textContent=a.method+' · '+a.width+'×'+a.height+' × '+a.frames; if(a.method==='missing_art_marker')sm.className='warn';e.append(img,link,sm);frag.append(e)}grid.append(frag)}render();</script></html>''')
# Preserve extraction script as provenance; it uses the original working directory and is not a portable build tool.
(P/'tools').mkdir(exist_ok=True);shutil.copy2(Path(__file__),P/'tools'/'build_working_pack.py')
# Compact overview contact sheet, at true display aspect ratio.
sel=['watch_day','watch_night','hub','mine_hybrid','inventory','craft','friends','build','market_buy','steps','academy','cooldown'];ov=Image.new('RGB',(6*146,2*385),'#171723');dr=ImageDraw.Draw(ov)
for i,id in enumerate(sel):
 im=Image.open(S/(id+'.png')).convert('RGB').resize((130,319),N);x=i%6*146+8;y=i//6*385+12;ov.paste(im,(x,y));dr.text((x,y+328),id,font=font(11),fill='white')
ov.save(P/'screen_overview.png');
# Archive the complete current project (no old Polish technical filenames).\n
out=R/'TimeCraft_Complete_v1.3.zip'
with zipfile.ZipFile(out,'w',zipfile.ZIP_DEFLATED,compresslevel=5) as z:
 for f in sorted(P.rglob('*')):
  if f.is_file():z.write(f,Path('TimeCraft')/f.relative_to(P))
with zipfile.ZipFile(out) as z:assert z.testzip() is None
print(json.dumps({k:v for k,v in report.items() if not isinstance(v,list)},indent=2));print('ZIP',out,out.stat().st_size)
