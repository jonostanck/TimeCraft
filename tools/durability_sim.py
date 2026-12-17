"""Tool, weapon and rod durability: how long each tier lasts at the real play pace.

usage: python3 -I tools/durability_sim.py [--seed S]   (about a minute)

Monte Carlo over play days (docs/content/items.md "Durability"; GAME_RULES §5, §8, §11):
- the play-time gate: 5-minute sessions, 4 a day on a typical day; about half the play is learning
  (~10 Academy rounds a day, the §5 pace of ~120 XP/day), the rest is split over gathering and fights;
- a 5-minute gathering session is a budget of effective taps (animations, looking, choosing a cell);
  75 taps make the §5 figure of ~40 blocks a session with a stone pickaxe;
- mine hits follow app/lua/app/domain/mine.lua: HP in half hits, the right tool deals 2 x power,
  a wrong tool on a soft block 1, every successful hit wears the tool 1;
- the mine tables are the per-world tables of items.md (tier weights 65/22/10/3);
- chopping: logs HP 2 need the axe, leaf/bush cells break by hand (no wear);
- fishing: the rod wears 1 per catch; fights: the weapon wears 1 per hit or shot;
- hoe: wears 1 per harvested plot; shears: 1 per sheep or llama present.
Prints, per tier, how many sessions and days a full tool lasts (median, p10, p90 over simulated
days) for three player profiles, and what repairs cost against what the mine yields.
"""
import random
import statistics
import sys

# ---- tool tiers: (id, rank for min_tool, power) -------------------------------------------------
TIERS = {
    'wooden': (1, 1), 'golden': (1, 3), 'stone': (2, 1), 'copper': (2, 1),
    'iron': (3, 2), 'diamond': (4, 3), 'neverite': (5, 3),
}
ORDER = ['wooden', 'golden', 'stone', 'copper', 'iron', 'diamond', 'neverite']
RANK = {'hand': 0, 'wood': 1, 'stone': 2, 'iron': 3, 'diamond': 4}

# candidate durabilities: today's code (mine_blocks.lua), and the block game's own numbers
CURRENT = {'wooden': 30, 'stone': 75, 'iron': 150, 'diamond': 300}
BLOCKGAME = {'wooden': 59, 'golden': 32, 'stone': 131, 'copper': 190, 'iron': 250,
             'diamond': 1561, 'neverite': 2031}
OTHER = {'fishing_rod': (40, 64), 'bow': (60, 384), 'crossbow': (100, 465), 'shears': (None, 238)}
# recommended (items.md): the block game's numbers, gold doubled so a golden tool lasts a session
RECOMMENDED = dict(BLOCKGAME, golden=64)

# ---- mine blocks: id -> (tool, hp, min_tool) -----------------------------------------------------
S, P = 'shovel', 'pickaxe'
B = {
    'dirt': (S, 1, 'hand'), 'grass_block': (S, 1, 'hand'), 'gravel': (S, 1, 'hand'),
    'clay': (S, 1, 'hand'), 'sand': (S, 1, 'hand'), 'red_sand': (S, 1, 'hand'),
    'mud': (S, 1, 'hand'), 'moss_block': (S, 1, 'hand'),
    'snow_block': (S, 1, 'hand'), 'spirit_sand': (S, 1, 'hand'),
    'stone': (P, 2, 'wood'), 'cobblestone': (P, 2, 'wood'), 'mossy_cobblestone': (P, 2, 'wood'),
    'granite': (P, 2, 'wood'), 'diorite': (P, 2, 'wood'), 'andesite': (P, 2, 'wood'),
    'deepstone': (P, 2, 'wood'), 'tuff': (P, 2, 'wood'), 'calcite': (P, 2, 'wood'),
    'dripstone': (P, 2, 'wood'), 'ice': (P, 2, 'wood'), 'packed_ice': (P, 2, 'wood'),
    'sandstone': (P, 2, 'wood'), 'terracotta': (P, 2, 'wood'), 'cinder_stone': (P, 1, 'wood'),
    'basalt': (P, 2, 'wood'), 'endless_stone': (P, 2, 'wood'),
    'coal_ore': (P, 3, 'wood'), 'copper_ore': (P, 3, 'stone'), 'iron_ore': (P, 3, 'stone'),
    'lapis_ore': (P, 3, 'stone'), 'amethyst': (P, 3, 'stone'), 'blue_ice': (P, 3, 'stone'),
    'prismstone': (P, 3, 'stone'), 'volcanic_quartz': (P, 3, 'wood'), 'glowrock': (P, 2, 'hand'),
    'obsidian': (P, 3, 'diamond'),
    'gold_ore': (P, 3, 'iron'), 'red_dust_ore': (P, 3, 'iron'), 'diamond_ore': (P, 3, 'iron'),
    'emerald_ore': (P, 3, 'iron'), 'gem': (P, 3, 'iron'), 'ancient_ore': (P, 3, 'diamond'),
    'treasure': (S, 1, 'hand'),
}
ORES_U = [('coal_ore', 3), ('copper_ore', 2), ('iron_ore', 2), ('lapis_ore', 1)]
ORES_R = [('gold_ore', 3), ('red_dust_ore', 3), ('diamond_ore', 2)]
# world -> (common, uncommon extras, rare extras, special) as (id, weight) lists
WORLDS = {
    'plains': ([('dirt', 2), ('grass_block', 2), ('gravel', 1), ('clay', 1), ('sand', 1), ('stone', 2), ('cobblestone', 2)], [], [], [('treasure', 1)]),
    'forest': ([('dirt', 3), ('gravel', 1), ('stone', 2), ('cobblestone', 2), ('mossy_cobblestone', 1)], [], [('gem', 2)], [('treasure', 1)]),
    'caverns': ([('stone', 3), ('cobblestone', 2), ('granite', 1), ('diorite', 1), ('andesite', 1), ('deepstone', 2), ('tuff', 1), ('calcite', 1), ('gravel', 1)],
                [('amethyst', 1)], [('emerald_ore', 0.5)], [('treasure', 1)]),
    'lush': ([('moss_block', 2), ('clay', 2), ('dripstone', 1), ('stone', 2), ('cobblestone', 1), ('mossy_cobblestone', 1)], [('amethyst', 1)], [('gem', 2)], [('treasure', 1)]),
    'snow': ([('snow_block', 2), ('ice', 1), ('packed_ice', 1), ('stone', 2), ('cobblestone', 2), ('gravel', 1)], [('blue_ice', 1)], [('gem', 2), ('emerald_ore', 0.5)], [('treasure', 1)]),
    'jungle': ([('mud', 2), ('dirt', 2), ('clay', 1), ('stone', 2), ('cobblestone', 1), ('mossy_cobblestone', 1)], [], [('gem', 2)], [('treasure', 1)]),
    'desert': ([('sand', 3), ('red_sand', 1), ('sandstone', 2), ('terracotta', 1), ('stone', 1)], [], [('gem', 2)], [('treasure', 1)]),
    'ocean': ([('sand', 3), ('gravel', 2), ('clay', 2), ('stone', 1)], [('prismstone', 2)], [('gem', 2)], [('treasure', 1)]),
    'cherry': ([('dirt', 2), ('grass_block', 1), ('stone', 2), ('cobblestone', 2), ('calcite', 1), ('gravel', 1)], [], [('gem', 2)], [('treasure', 1)]),
    'never': ([('cinder_stone', 3), ('basalt', 3), ('spirit_sand', 1), ('gravel', 1)],
              [('volcanic_quartz', 2), ('glowrock', 2)], [('gem', 2)], [('treasure', 3), ('ancient_ore', 1)]),
    'endless': ([('endless_stone', 4), ('stone', 1), ('gravel', 1)], [('obsidian', 1)], [('gem', 2)], [('treasure', 1)]),
}
TIER_W = [('C', 65), ('U', 22), ('R', 10), ('S', 3)]
TAPS_MINE, TAPS_CHOP, CATCHES = 75, 75, 20  # 75 taps = ~40 blocks with a stone pickaxe (§5)


def choose(rng, pairs):
    tot = sum(w for _, w in pairs)
    r = rng.random() * tot
    for v, w in pairs:
        r -= w
        if r < 0:
            return v
    return pairs[-1][0]


def pool(world, tier):
    c, u, r, s = WORLDS[world]
    return {'C': c, 'U': ORES_U + u, 'R': ORES_R + r, 'S': s}[tier]


def hits(block, tier):
    """Taps to break `block` with the best tool of `tier` (or the hand), and the tool kind worn."""
    tool, hp, need = B[block]
    rank, power = TIERS[tier]
    if rank >= RANK[need]:
        return -(-2 * hp // (2 * power)), tool
    if need == 'hand':
        return 2 * hp, None  # hand on a soft block
    return None, None


def mine_session(rng, world, tier):
    """One 5-minute mining session: wear by tool kind, blocks broken, finds by id."""
    taps, wear, blocks, finds = TAPS_MINE, {P: 0, S: 0}, 0, {}
    while True:
        t = choose(rng, TIER_W)
        b = choose(rng, pool(world, t))
        n, kind = hits(b, tier)
        if n is None:
            continue  # the mine never offers a block the tools cannot mine
        if taps < n:
            break
        taps -= n
        blocks += 1
        finds[b] = finds.get(b, 0) + 1
        if kind:
            wear[kind] += n
    return wear, blocks, finds


def chop_session(rng, tier):
    taps, wear = TAPS_CHOP, 0
    power = TIERS[tier][1]
    while True:
        if rng.random() < 0.6:  # log cell, HP 2
            n = -(-2 * 2 // (2 * power))
            if taps < n:
                break
            taps -= n
            wear += n
        else:  # leaves or bush: one tap by hand
            if taps < 1:
                break
            taps -= 1
    return wear


# player profiles: sessions a day spent on each activity (out of ~4; the rest is learning), fights,
# farm harvests, sheep/llama presents
PROFILES = {
    'light': dict(mine=0.5, chop=0.3, fish=0.2, fights=1, harvests=4, shear=1),
    'typical': dict(mine=0.8, chop=0.5, fish=0.4, fights=2, harvests=8, shear=3),
    'keen': dict(mine=1.5, chop=0.8, fish=0.6, fights=3, harvests=12, shear=6),
}
# mobs by world order: (health) and the newest-mob fights the typical child picks
MOB_HEALTH = [6, 8, 8, 10, 10, 10, 12, 12, 12, 14, 16]
DMG = {'wooden': 2, 'stone': 3, 'copper': 3, 'golden': 4, 'iron': 4, 'diamond': 5, 'neverite': 6,
       'bow': 3, 'crossbow': 4}


def sessions_today(rng, rate):
    """Whole sessions of an activity on one day: Poisson-like around `rate`."""
    n, x = 0, rng.random()
    p = pow(2.718281828, -rate)
    acc = p
    while x > acc and n < 6:
        n += 1
        p *= rate / n
        acc += p
    return n


def days_to_wear(rng, prof, dur, daily_wear, trials=4000):
    out = []
    for _ in range(trials):
        left, d = dur, 0
        while left > 0 and d < 2000:
            left -= daily_wear(rng, prof)
            d += 1
        out.append(d)
    out.sort()
    return out[len(out) // 2], out[len(out) // 10], out[9 * len(out) // 10]


def main():
    seed = 7
    a = sys.argv[1:]
    if '--seed' in a:
        seed = int(a[a.index('--seed') + 1])
    rng = random.Random(seed)

    # 1. per-session wear in the mine, averaged over the worlds a child of that tool tier plays
    print(f'## Mine: one 5-minute session ({TAPS_MINE} effective taps), all worlds averaged\n')
    print('| tier | blocks/session | pickaxe wear | shovel wear | blocks per pickaxe point |')
    print('|---|---:|---:|---:|---:|')
    per_session = {}
    for tier in ORDER:
        pw, sw, bl = [], [], []
        for _ in range(3000):
            w = rng.choice(list(WORLDS))
            wear, blocks, _ = mine_session(rng, w, tier)
            pw.append(wear[P]); sw.append(wear[S]); bl.append(blocks)
        per_session[tier] = (statistics.mean(pw), statistics.mean(sw), statistics.mean(bl))
        print(f'| {tier} | {statistics.mean(bl):.0f} | {statistics.mean(pw):.0f} | {statistics.mean(sw):.0f} | '
              f'{statistics.mean(bl) / max(1, statistics.mean(pw) + statistics.mean(sw)):.2f} |')

    def pick_day(tier):
        def f(rng, prof):
            n = sessions_today(rng, prof['mine'])
            return sum(mine_session(rng, rng.choice(list(WORLDS)), tier)[0][P] for _ in range(n))
        return f

    def axe_day(tier):
        def f(rng, prof):
            return sum(chop_session(rng, tier) for _ in range(sessions_today(rng, prof['chop'])))
        return f

    def sword_day(weapon):
        def f(rng, prof):
            t = 0
            for _ in range(sessions_today(rng, prof['fights'])):
                hp = rng.choice(MOB_HEALTH)
                t += -(-hp // DMG[weapon])
            return t
        return f

    def rod_day(rng, prof):
        return sum(max(5, int(rng.gauss(CATCHES, 4))) for _ in range(sessions_today(rng, prof['fish'])))

    def hoe_day(rng, prof):
        return sessions_today(rng, prof['harvests'] / 4) * 4

    def shear_day(rng, prof):
        return sessions_today(rng, prof['shear'])

    def table(title, fn_of_tier, names, durs):
        print(f'\n## {title}: days a full tool lasts (median / p10 / p90)\n')
        print('| item | durability | ' + ' | '.join(PROFILES) + ' |')
        print('|---|---:|' + '---:|' * len(PROFILES))
        for nm in names:
            d = durs.get(nm)
            if not d:
                continue
            cells = []
            for pn, prof in PROFILES.items():
                m, lo, hi = days_to_wear(rng, prof, d, fn_of_tier(nm), trials=800)
                cells.append(f'{m} ({lo}–{hi})')
            print(f'| {nm} | {d} | ' + ' | '.join(cells) + ' |')

    table('Pickaxe, today\'s code', pick_day, ORDER, CURRENT)
    table('Pickaxe, recommended', pick_day, ORDER, RECOMMENDED)
    table('Axe, recommended', axe_day, ORDER, RECOMMENDED)
    table('Sword, recommended', sword_day, ORDER, RECOMMENDED)
    table('Bow and crossbow, block game (recommended)', sword_day, ['bow', 'crossbow'],
          {'bow': OTHER['bow'][1], 'crossbow': OTHER['crossbow'][1]})
    table('Bow and crossbow, today\'s GAME_RULES', sword_day, ['bow', 'crossbow'],
          {'bow': OTHER['bow'][0], 'crossbow': OTHER['crossbow'][0]})
    table('Hoe, recommended', lambda t: hoe_day, ORDER, RECOMMENDED)
    table('Fishing rod (today 40 / block game 64)', lambda t: rod_day, ['rod40', 'rod64'], {'rod40': 40, 'rod64': 64})
    table('Shears (block game 238)', lambda t: shear_day, ['shears'], {'shears': 238})

    # 3. repairs against income: one repair = 1 material, +40 % of the maximum
    print('\n## Repairs vs. what the mine yields (typical profile, recommended numbers)\n')
    print('| pickaxe | pickaxe wear/day | repairs/day | material/day needed | that material mined/day | share |')
    print('|---|---:|---:|---:|---:|---:|')
    mat = {'stone': 'cobblestone', 'copper': 'copper_ore', 'iron': 'iron_ore', 'golden': 'gold_ore',
           'diamond': 'diamond_ore', 'neverite': 'ancient_ore'}
    prof = PROFILES['typical']
    for tier in ['stone', 'copper', 'iron', 'golden', 'diamond', 'neverite']:
        wear_day, found = 0, 0
        n = 3000
        for _ in range(n):
            w = 'never' if tier == 'neverite' else rng.choice(list(WORLDS))
            wear, _, _ = mine_session(rng, w, tier)
            wear_day += wear[P]
            _, _, finds = mine_session(rng, w, 'iron' if tier == 'golden' else tier)
            found += finds.get(mat[tier], 0) * (2 if tier == 'copper' else 1)
        wear_day = wear_day / n * prof['mine']
        found = found / n * prof['mine']
        rep = wear_day / (0.4 * RECOMMENDED[tier])
        share = rep / found if found else float('inf')
        print(f'| {tier} | {wear_day:.0f} | {rep:.2f} | {rep:.2f} {mat[tier]} | {found:.2f} | {share:.0%} |')
    print('\n(neverite: mining in the Never only; copper ore drops 2; gold ore is mined with an iron pickaxe.)')


if __name__ == '__main__':
    main()
