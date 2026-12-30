package demo.city;

import uk.ac.manchester.tornado.api.KernelContext;
import uk.ac.manchester.tornado.api.math.TornadoMath;
import uk.ac.manchester.tornado.api.types.arrays.FloatArray;
import uk.ac.manchester.tornado.api.types.arrays.IntArray;

/** Draws the city: for each pixel, what a ray from the eye meets. Houses have exact edges and measured, mapped or guessed heights. Meters, x to the east, y to the north, z above the sea. */
final class City {

    static final int WIDTH = 1800, HEIGHT = 1008; // of a full picture; while the camera moves, pictures can be smaller
    static final int SIDE = 3000, PHOTO = 2 * SIDE, SMALL = SIDE / 8, BIG = (SIDE + 63) / 64; // cells of 1, 0.5, 8 and 64 meters
    static final int CELLS = SIDE * SIDE, PIXELS = PHOTO * PHOTO;
    static final int FAR = 1400, CELL = 8; // the land around, and its meters per cell
    static final int AROUND = 640; // cells of one meter, for each of three places outside the middle: Old Trafford, the Etihad Stadium, the university
    static final int WALLS = 128, FACTS = 16, WALL_W = 1280, WALL_H = 960, LEVELS = 5, STYLES = 24; // pictures of walls, each also in smaller sizes, behind a table with some numbers for each of them; the first are styles, the others real buildings
    /** The shapes of the houses. For each layer and square meter the roof there, 0 for none, or minus one minus the place of a list if walls pass: the roof in the middle of the cell, how many walls, and their numbers. Behind the lists are the two roofs beside each wall, first the one to its left. Before all stands where the lists, these pairs, and the walls behind the roofs begin.
     * A roof is ROOF numbers: its height in its middle, how much it rises for each meter to the east and south, the middle, how steep it falls to all four sides (less than 0: the roof of an old house, with the height of the eaves, half its width and how high it can be), the direction of its walls, its eaves, which wall picture, a number for the house with its look, its top, the ground, the distance from the cathedral, the year in steps, the step in which it came or went, and the eaves of the main part of the house.
     * A wall is WALL numbers: from x, y to x, y, how far along the whole wall that is, and how long the whole wall is. x, y are meters from the north-west corner. */
    static final float VIVID = 0.65f; // how much stronger the colors are on the screen
    static final int LAYERS = 8, SETS = 9, ASIDE = 100, NEXT = 700, OUTSIDE = 2; // behind the layers is a square with the three places outside, side by side, and this is the number of its world after the two times
    static final int HEAD = 4, ROOF = 17, WALL = 7;
    static final int BLOCKS = 3 * CELLS, HUGE = BLOCKS + 3 * SMALL * SMALL, HIGH = HUGE + 3 * BIG * BIG; // where the highest places of larger blocks begin
    static final float MIDDLE_X = 0.513f, MIDDLE_Y = 0.507f; // the point of a cell whose roof is noted
    static final int SHEET_W = 2400, SHEET_H = 1538; // the painting
    static final float UNIT = 10.5f; // meters per step of the distance from the cathedral
    /** Eye (0-2), right, up, ahead (3-11), focal length and how far the middle is moved down, in pixels (12, 13), how far the pixel is moved for smooth edges (14, 15), how many pictures are added up already (16), how much of the picture is the painting (17), the way the painter looks: x, y (18, 19), his focal length in pixels of the painting (20), the row of his horizon (21), the sun (22-24), how much it is night (25), the window into another time: 0 none, 1 all to the right of x, 2 a circle (26), x, y and radius in pixels (27-29), how much the houses look built and not like paper (30), how red the houses of a known year are (31), how many pixels this picture is wide and high (33, 34), how much its focal length is stretched for whole squares of pixels (35), which heights to make again (38), then two times: one for the picture, one for the window. */
    static final int VIEW = 104, BEFORE = 80, FRAME = 98, KEEP = 99, EXPOSE = 100, HIGHEST = 101, AGAIN = 38, WINDOW = 26, WIDE = 33, TALL = 34, STRETCH = 35, TIME = 40, OTHER = 60;
    /** In a time: how high the houses of the five plans stand (0-4), the year in steps (5), how far from the cathedral the city that is measured has come (6), how much of what came after 2020 stands (7), how much it is today around the city and in the sky (8), how much of each plan's ink is on the ground (9-13). */
    static final int YEAR = 5, REACH = 6, LATE = 7, DAY = 8, INK = 9, PLANS = 5;
    /** How deep the walls are: for each wall picture one that is half as wide and high, in three sizes. In a number: how far a place stands out (8 bits), which way it is turned, to the right and up (8 bits each), and how far the places around it stand out (8 bits). */
    static final int DEEP_W = WALL_W / 2, DEEP_H = WALL_H / 2, DEEP_LEVELS = 3, DEEP = DEEP_W * DEEP_H * 21 / 16, HAS_DEEP = 6, DEEP_FROM = 7, MIDDLE = 8;
    static final float DEPTH = 0.28f; // meters from the glass to the ledges that stand out most: a guess
    /** The light that comes from the sky and from other houses, for each square of 2 x 2 pixels: red, green, blue, of how many pictures, one over the distance, the direction of the surface. One half is of this picture, the other of the last one. Before them is room for what the rays meet. */
    static final int GLOW = 6, SQUARES = WIDTH * HEIGHT / 4, NOTES = 3 * SQUARES;
    private static final float HALF = SIDE / 2f, NEVER = 1e9f, LOW = 0.002f, TOP = 330f; // nothing is higher than that
    private static final int GROUND = 0, DATED = 2, NOW = 3, TREE = 4, GONE = 5, NEW = 6, OLD = 10; // and one more for each later plan

    private City() {
    }

    static float clamp(float v) {
        return TornadoMath.max(0f, TornadoMath.min(1f, v));
    }

    static float mix(float a, float b, float f) {
        return a + (b - a) * f;
    }

    static float smooth(float from, float to, float v) {
        float f = clamp((v - from) / (to - from));
        return f * f * (3f - 2f * f);
    }

    static float hash(int x, int y) {
        int h = x * 374761393 + y * 668265263;
        h = (h ^ (h >>> 13)) * 1274126177;
        return ((h ^ (h >>> 16)) & 0xffff) / 65536f;
    }

    static float part(float v) {
        return v - TornadoMath.floor(v);
    }

    /** Soft hills between 0 and 1. */
    static float noise(float x, float y) {
        float bx = TornadoMath.floor(x);
        float by = TornadoMath.floor(y);
        float fx = x - bx;
        float fy = y - by;
        fx = fx * fx * (3f - 2f * fx);
        fy = fy * fy * (3f - 2f * fy);
        int ix = (int) bx;
        int iy = (int) by;
        return mix(mix(hash(ix, iy), hash(ix + 1, iy), fx), mix(hash(ix, iy + 1), hash(ix + 1, iy + 1), fx), fy);
    }

    // ---- what stands. In a thing: its height in quarter meters (10 bits), its distance from the cathedral (8), its year in steps, 0 if it is not known (8), 1 for a house (1), its look (3).

    static float arrived(int thing, float reach) {
        return smooth(0f, 90f, reach - ((thing >> 10) & 255) * UNIT);
    }

    /** Whether a layer has houses in this time: 0 today, 1 gone since 2002, 2 newer than 2020, then the five plans. */
    static boolean shown(FloatArray view, int t, int layer) {
        return layer == 0 || (layer == 1 ? view.get(t + REACH) > 0f : (layer == 2 ? view.get(t + LATE) > 0f : view.get(t + layer - 3) > 0f));
    }

    /** How far a house stands, from 0 to 1. */
    static float stands(FloatArray view, FloatArray forms, int t, int layer, int roof) {
        int r = roof * ROOF;
        float there = smooth(0f, 90f, view.get(t + REACH) - forms.get(r + 13) * UNIT);
        float year = view.get(t + YEAR);
        float step = forms.get(r + 14);
        float came = forms.get(r + 15);
        float is = there;
        if (layer == 0 && step > 0f) {
            is = smooth(step - TornadoMath.min(4f, step), step, year);
        } else if (layer == 0 && came > 0f) {
            is = there * smooth(came - 1f, came, year);
        } else if (layer == 1) {
            is = there * (1f - smooth(came - 1f, came, year));
        } else if (layer == 2) {
            is = view.get(t + LATE);
        } else if (layer == LAYERS) {
            is = view.get(t + DAY);
        } else if (layer > 2) {
            is = view.get(t + layer - 3) * (1f - there);
        }
        return is;
    }

    /** The highest place of a house above the sea. */
    static float top(FloatArray view, FloatArray forms, int t, int layer, int roof) {
        float is = roof > 0 ? (layer == LAYERS ? 1f : stands(view, forms, t, layer, roof)) : 0f;
        return is > LOW ? forms.get(roof * ROOF + 12) + is * forms.get(roof * ROOF + 11) : 0f;
    }

    /** The highest that there can be in a cell, for looking over it quickly. */
    static void build(KernelContext ctx, FloatArray view, FloatArray ground, IntArray things, IntArray shapes, FloatArray forms, FloatArray high) {
        int id = ctx.globalIdx;
        int world = id / CELLS;
        if (id < 3 * CELLS && (((int) view.get(AGAIN) >> world) & 1) == 1) {
            int cell = id % CELLS;
            int t = world == 1 ? OTHER : TIME;
            int from = world == OUTSIDE ? CELLS + cell : cell;
            int thing = things.get(from);
            float most = ground.get(from);
            if (((thing >> 26) & 1) == 0) {
                most += 0.25f * (thing & 1023) * (world == OUTSIDE ? 1f : arrived(thing, view.get(t + REACH)));
            }
            for (int layer = world == OUTSIDE ? LAYERS : 0; layer < (world == OUTSIDE ? SETS : LAYERS); layer++) {
                if (layer == LAYERS || shown(view, t, layer)) {
                    int what = shapes.get(HEAD + layer * CELLS + cell);
                    if (what > 0) {
                        most = TornadoMath.max(most, top(view, forms, t, layer, what));
                    } else if (what < 0) {
                        int at = shapes.get(0) - what - 1;
                        int many = shapes.get(at + 1);
                        for (int i = 0; i < many; i++) {
                            int pair = shapes.get(1) + 2 * shapes.get(at + 2 + i);
                            most = TornadoMath.max(most, TornadoMath.max(top(view, forms, t, layer, shapes.get(pair)), top(view, forms, t, layer, shapes.get(pair + 1))));
                        }
                    }
                }
            }
            high.set(id, most + 0.1f);
        }
    }

    /** The highest place in each block and right around it, for both times. */
    static void highest(KernelContext ctx, FloatArray view, FloatArray high, int from, int to, int wide, int blocks, int size) {
        int id = ctx.globalIdx;
        int world = id / (blocks * blocks);
        if (id < 3 * blocks * blocks && (((int) view.get(AGAIN) >> world) & 1) == 1) {
            int one = id % (blocks * blocks);
            int base = from + world * wide * wide;
            int x = (one % blocks) * size;
            int y = (one / blocks) * size;
            float most = 0f;
            for (int j = -1; j <= size; j++) {
                for (int i = -1; i <= size; i++) {
                    int cx = TornadoMath.max(0, TornadoMath.min(wide - 1, x + i));
                    int cy = TornadoMath.max(0, TornadoMath.min(wide - 1, y + j));
                    most = TornadoMath.max(most, high.get(base + cy * wide + cx));
                }
            }
            high.set(to + id, most);
        }
    }

    /** @param from where the map begins @param x, y in cells, from the north-west corner */
    static float height(FloatArray map, int from, int wide, float x, float y) {
        float gx = TornadoMath.max(0f, TornadoMath.min(wide - 1.01f, x - 0.5f));
        float gy = TornadoMath.max(0f, TornadoMath.min(wide - 1.01f, y - 0.5f));
        int ix = (int) gx;
        int iy = (int) gy;
        float fx = gx - ix;
        float fy = gy - iy;
        int at = from + iy * wide + ix;
        return (map.get(at) * (1f - fx) + map.get(at + 1) * fx) * (1f - fy) + (map.get(at + wide) * (1f - fx) + map.get(at + wide + 1) * fx) * fy;
    }

    /** The same for ten bits of the cells of one meter, in quarter meters. @return meters */
    static float bits(IntArray map, int from, int shift, float x, float y) {
        float gx = TornadoMath.max(0f, TornadoMath.min(SIDE - 1.01f, x - 0.5f));
        float gy = TornadoMath.max(0f, TornadoMath.min(SIDE - 1.01f, y - 0.5f));
        int ix = (int) gx;
        int iy = (int) gy;
        float fx = gx - ix;
        float fy = gy - iy;
        int at = from + iy * SIDE + ix;
        float a = ((map.get(at) >> shift) & 1023) * (1f - fx) + ((map.get(at + 1) >> shift) & 1023) * fx;
        float b = ((map.get(at + SIDE) >> shift) & 1023) * (1f - fx) + ((map.get(at + SIDE + 1) >> shift) & 1023) * fx;
        return 0.25f * (a * (1f - fy) + b * fy);
    }

    /** How far it is to an edge, less than 0 inside, up to 8 meters. The photos are: the old maps, the map of today, the edges of the houses of 1650, 1809, 1850 and of those that are gone since 2002, the edges of today's houses, the new ones, the trees and the roads, then the edges of the houses of 1889 and 1955. They are only for the shade beside the houses and for the trees. The old maps have the plan of 1889 in their highest bits, and the map of today that of 1955. */
    static float edge(IntArray photo, int from, int shift, float x, float y) {
        float gx = TornadoMath.max(0f, TornadoMath.min(PHOTO - 1.01f, 2f * x - 0.5f));
        float gy = TornadoMath.max(0f, TornadoMath.min(PHOTO - 1.01f, 2f * y - 0.5f));
        int ix = (int) gx;
        int iy = (int) gy;
        float fx = gx - ix;
        float fy = gy - iy;
        int at = from + iy * PHOTO + ix;
        float a = ((photo.get(at) >> shift) & 255) * (1f - fx) + ((photo.get(at + 1) >> shift) & 255) * fx;
        float b = ((photo.get(at + PHOTO) >> shift) & 255) * (1f - fx) + ((photo.get(at + PHOTO + 1) >> shift) & 255) * fx;
        return (a * (1f - fy) + b * fy - 128f) / 16f;
    }

    /** The same for one of the five plans. */
    static float plan(IntArray photo, int k, float x, float y) {
        return edge(photo, k < 3 ? 2 * PIXELS : 4 * PIXELS, k < 3 ? 8 * k : 8 * (k - 3), x, y);
    }

    /** At least so far away is anything that can stand in this time. */
    static float gap(FloatArray view, IntArray photo, int t, float x, float y) {
        float d = edge(photo, 3 * PIXELS, 0, x, y);
        for (int k = 0; k < PLANS; k++) {
            if (view.get(t + k) > 0f) {
                d = TornadoMath.min(d, plan(photo, k, x, y));
            }
        }
        if (view.get(t + REACH) > 0f) {
            d = TornadoMath.min(d, edge(photo, 2 * PIXELS, 24, x, y));
            d = TornadoMath.min(d, edge(photo, 3 * PIXELS, 16, x, y));
        }
        if (view.get(t + LATE) > 0f) {
            d = TornadoMath.min(d, edge(photo, 3 * PIXELS, 8, x, y));
        }
        return d;
    }

    /** The roof in a place of a cell: beyond the last wall on the way from the middle of the cell to there. */
    static int roofAt(IntArray shapes, FloatArray forms, int layer, int cell, float x, float y) {
        int what = shapes.get(HEAD + layer * CELLS + cell);
        int is = what;
        if (what < 0) {
            int at = shapes.get(0) - what - 1;
            is = shapes.get(at);
            int many = shapes.get(at + 1);
            float mx = cell % SIDE + MIDDLE_X;
            float my = cell / SIDE + MIDDLE_Y;
            float dx = x - mx;
            float dy = y - my;
            float last = 0f;
            for (int i = 0; i < many; i++) {
                int wall = shapes.get(at + 2 + i);
                int w = shapes.get(2) + wall * WALL;
                float ax = forms.get(w);
                float ay = forms.get(w + 1);
                float bx = forms.get(w + 2) - ax;
                float by = forms.get(w + 3) - ay;
                float turn = bx * dy - by * dx;
                if (turn != 0f) {
                    float s = (by * (mx - ax) - bx * (my - ay)) / turn;
                    float along = (dy * (mx - ax) - dx * (my - ay)) / turn;
                    if (s > last && s <= 1f && along >= 0f && along <= 1f) {
                        last = s;
                        is = shapes.get(shapes.get(1) + 2 * wall + (turn > 0f ? 0 : 1));
                    }
                }
            }
        }
        return is;
    }

    /** One of the planes that a roof is the lowest of. @return how high it is in a place, or how much it rises along a direction if only is 0 */
    static float plane(FloatArray forms, int r, int k, float x, float y, float only) {
        float steep = forms.get(r + 5);
        float h = forms.get(r) * only;
        if (steep == 0f) {
            h += forms.get(r + 1) * x + forms.get(r + 2) * y;
        } else {
            float cos = forms.get(r + 6);
            float sin = forms.get(r + 7);
            float u = x * cos + y * sin;
            float v = y * cos - x * sin;
            if (steep > 0f) {
                h -= steep * (k == 0 ? u : (k == 1 ? -u : (k == 2 ? v : -v)));
            } else {
                h += k == 2 ? forms.get(r + 2) * only : -steep * (forms.get(r + 1) * only + (k == 0 ? v : -v));
            }
        }
        return h;
    }

    static int planes(FloatArray forms, int r) {
        float steep = forms.get(r + 5);
        return steep == 0f ? 1 : (steep > 0f ? 4 : 3);
    }

    /** How high a roof is above the ground of its house. */
    static float over(FloatArray forms, int roof, float x, float y) {
        int r = roof * ROOF;
        float h = NEVER;
        int many = planes(forms, r);
        for (int k = 0; k < many; k++) {
            h = TornadoMath.min(h, plane(forms, r, k, x - forms.get(r + 3), y - forms.get(r + 4), 1f));
        }
        return h;
    }

    /** Where a ray is first under a roof. @param is how far the house stands @return meters, or NEVER */
    static float under(FloatArray forms, int roof, float is, float x0, float y0, float oz, float dx, float ey, float dz, float from, float to) {
        int r = roof * ROOF;
        float x = x0 - forms.get(r + 3);
        float y = y0 - forms.get(r + 4);
        float z = oz - forms.get(r + 12);
        float a = from;
        float b = to;
        int many = planes(forms, r);
        for (int k = 0; k < many; k++) {
            float above = z - is * plane(forms, r, k, x, y, 1f);
            float rise = dz - is * plane(forms, r, k, dx, ey, 0f);
            if (TornadoMath.abs(rise) < 1e-7f) {
                b = above > 0f ? -1f : b;
            } else if (rise < 0f) {
                a = TornadoMath.max(a, -above / rise);
            } else {
                b = TornadoMath.min(b, -above / rise);
            }
        }
        return a <= b ? a : NEVER;
    }

    /** What a ray meets of one layer in one cell. @param note where to write which roof, which wall or -1, and the roof before the wall @return meters, or NEVER */
    static float meet(FloatArray view, IntArray shapes, FloatArray forms, FloatArray note, int id, int t0, int layer, int cell, float x0, float y0, float oz, float dx, float ey, float dz, float from, float to, float best) {
        float found = NEVER;
        int what = shapes.get(HEAD + layer * CELLS + cell);
        if (what != 0) {
            int now = what > 0 ? what : roofAt(shapes, forms, layer, cell, x0 + from * dx, y0 + from * ey);
            int at = what > 0 ? 0 : shapes.get(0) - what - 1;
            int many = what > 0 ? 0 : shapes.get(at + 1);
            int wall = -1;
            int before = 0;
            float a = from;
            boolean go = true;
            for (int step = 0; step < 14 && go; step++) {
                float next = to;
                int through = -1;
                boolean left = false;
                for (int i = 0; i < many; i++) {
                    int one = shapes.get(at + 2 + i);
                    int w = shapes.get(2) + one * WALL;
                    float ax = x0 - forms.get(w);
                    float ay = y0 - forms.get(w + 1);
                    float bx = forms.get(w + 2) - forms.get(w);
                    float by = forms.get(w + 3) - forms.get(w + 1);
                    float turn = bx * ey - by * dx;
                    if (turn != 0f) {
                        float s = (by * ax - bx * ay) / turn;
                        if ((s > a || (s == a && one > wall)) && s < next) {
                            float along = TornadoMath.abs(bx) > TornadoMath.abs(by) ? (ax + s * dx) / bx : (ay + s * ey) / by;
                            if (along >= -1e-4f && along <= 1.0001f) {
                                next = s;
                                through = one;
                                left = turn > 0f;
                            }
                        }
                    }
                }
                if (now > 0) {
                    float is = stands(view, forms, t0, layer, now);
                    if (is > LOW) {
                        float t = under(forms, now, is, x0, y0, oz, dx, ey, dz, a, next);
                        if (t < best) {
                            found = t;
                            note.set(3 * id, now * SETS + layer);
                            note.set(3 * id + 1, t <= a ? wall : -1);
                            note.set(3 * id + 2, before);
                        }
                        go = t == NEVER;
                    }
                }
                if (through < 0) {
                    go = false;
                } else {
                    int pair = shapes.get(1) + 2 * through;
                    now = shapes.get(pair + (left ? 0 : 1));
                    before = shapes.get(pair + (left ? 1 : 0));
                    wall = through;
                    a = next;
                    go = go && a < best;
                }
            }
        }
        return found;
    }

    /** How far it is to an edge of the roof behind which it goes down, up to half a meter. */
    static float brim(FloatArray view, IntArray shapes, FloatArray forms, int t0, int layer, int roof, float x, float y) {
        int cell = TornadoMath.max(0, TornadoMath.min(SIDE - 1, (int) y)) * SIDE + TornadoMath.max(0, TornadoMath.min(SIDE - 1, (int) x));
        int what = shapes.get(HEAD + layer * CELLS + cell);
        float d = 0.5f;
        if (what < 0) {
            int at = shapes.get(0) - what - 1;
            int many = shapes.get(at + 1);
            float high = over(forms, roof, x, y);
            for (int i = 0; i < many; i++) {
                int one = shapes.get(at + 2 + i);
                int pair = shapes.get(1) + 2 * one;
                int other = shapes.get(pair) == roof ? shapes.get(pair + 1) : (shapes.get(pair + 1) == roof ? shapes.get(pair) : -1);
                if (other >= 0 && (other == 0 || over(forms, other, x, y) < high - 1f)) {
                    int w = shapes.get(2) + one * WALL;
                    float ax = x - forms.get(w);
                    float ay = y - forms.get(w + 1);
                    float bx = forms.get(w + 2) - forms.get(w);
                    float by = forms.get(w + 3) - forms.get(w + 1);
                    float s = clamp((ax * bx + ay * by) / (bx * bx + by * by));
                    d = TornadoMath.min(d, TornadoMath.sqrt((ax - s * bx) * (ax - s * bx) + (ay - s * by) * (ay - s * by)));
                }
            }
        }
        return d;
    }

    /** @return how high above the ground something is in this place, in meters */
    static float standing(FloatArray view, FloatArray ground, IntArray shapes, FloatArray forms, int t, float x, float y) {
        int cell = TornadoMath.max(0, TornadoMath.min(SIDE - 1, (int) y)) * SIDE + TornadoMath.max(0, TornadoMath.min(SIDE - 1, (int) x));
        float most = 0f;
        for (int layer = 0; layer < LAYERS; layer++) {
            int roof = shown(view, t, layer) ? roofAt(shapes, forms, layer, cell, x, y) : 0;
            float is = roof > 0 ? stands(view, forms, t, layer, roof) : 0f;
            if (is > LOW) {
                most = TornadoMath.max(most, forms.get(roof * ROOF + 12) + is * over(forms, roof, x, y) - ground.get(cell));
            }
        }
        return most;
    }

    /** Whether there is a leaf or a twig. */
    static boolean leaf(IntArray things, IntArray photo, boolean outside, float reach, float x, float y, float up) {
        int from = outside ? CELLS : 0;
        int thing = things.get(from + TornadoMath.max(0, TornadoMath.min(SIDE - 1, (int) y)) * SIDE + TornadoMath.max(0, TornadoMath.min(SIDE - 1, (int) x)));
        float high = bits(things, from, 0, x, y) * (outside ? 1f : arrived(thing, reach));
        float d = outside ? -8f : edge(photo, 3 * PIXELS, 16, x, y);
        float round = high * (0.55f + 0.45f * clamp(-d * 0.7f));
        boolean is = d < 0f && ((thing >> 26) & 1) == 0 && up < round && up > 0.28f * high;
        if (is) {
            float clump = hash((int) (x * 1.3f) * 31 + (int) (up * 1.3f + 40f), (int) (y * 1.3f));
            is = clump > 0.25f && hash((int) (x * 5.5f) * 31 + (int) (up * 5.5f + 40f), (int) (y * 5.5f)) > 0.45f;
        }
        return is;
    }

    /** Which of the places that are measured to the meter this is, or -1. @param x, y in cells of the land around */
    static int place(float x, float y) {
        float mx = x * CELL - FAR * CELL / 2f;
        float my = FAR * CELL / 2f - y * CELL;
        int is = -1;
        for (int k = 0; k < 3; k++) {
            if (TornadoMath.abs(mx - placeX(k)) < AROUND / 2f - 2f && TornadoMath.abs(my - placeY(k)) < AROUND / 2f - 2f) {
                is = k;
            }
        }
        return is;
    }

    static float placeX(int k) {
        return k == 0 ? -3147f : (k == 1 ? 2900f : 690f);
    }

    static float placeY(int k) {
        return k == 0 ? -1915f : (k == 1 ? 320f : -1650f);
    }

    /** The cell that is so far to the east of the middle of the city, in its square or in that of the places outside. */
    static float east(int k, float x) {
        return k < 0 ? x + HALF : x - placeX(k) + AROUND / 2f + ASIDE + k * NEXT;
    }

    static float south(int k, float y) {
        return k < 0 ? HALF - y : placeY(k) + AROUND / 2f + ASIDE - y;
    }

    /** How high the houses in a cell of the land around are. */
    static float block(FloatArray far, float x, float y) {
        return far.get(2 * FAR * FAR + TornadoMath.max(0, TornadoMath.min(FAR - 1, (int) y)) * FAR + TornadoMath.max(0, TornadoMath.min(FAR - 1, (int) x)));
    }

    /** The land around: bare in the old times, with its houses and trees today. */
    static float land(FloatArray far, float x, float y, float today) {
        float bare = height(far, 0, FAR, x, y);
        float high = TornadoMath.max(height(far, FAR * FAR, FAR, x, y), bare + block(far, x, y));
        return today > 0f && place(x, y) >= 0 ? bare - 4f : mix(bare, high, today); // these places are drawn more exactly
    }

    /** How far it is to the edge of a block. */
    static float leave(float x, float y, float dx, float dy, float size) {
        float bx = TornadoMath.floor(x / size) * size;
        float by = TornadoMath.floor(y / size) * size;
        float tx = dx > 1e-6f ? (bx + size - x) / dx : (dx < -1e-6f ? (bx - x) / dx : NEVER);
        float ty = dy > 1e-6f ? (by + size - y) / dy : (dy < -1e-6f ? (by - y) / dy : NEVER);
        return TornadoMath.max(0f, TornadoMath.min(tx, ty)) + 0.02f;
    }

    /** @param edge how far the edges of a square are from its middle @return meters until a ray is inside: 0 if it begins there, or never */
    static float enter(float ox, float oy, float dx, float dy, float edge) {
        float ax = TornadoMath.abs(dx) > 1e-6f ? dx : 1e-6f;
        float ay = TornadoMath.abs(dy) > 1e-6f ? dy : 1e-6f;
        float x1 = (-edge - ox) / ax;
        float x2 = (edge - ox) / ax;
        float y1 = (-edge - oy) / ay;
        float y2 = (edge - oy) / ay;
        float in = TornadoMath.max(TornadoMath.min(x1, x2), TornadoMath.min(y1, y2));
        float out = TornadoMath.min(TornadoMath.max(x1, x2), TornadoMath.max(y1, y2));
        return out <= TornadoMath.max(0f, in) ? NEVER : TornadoMath.max(0f, in);
    }

    /** Follows a ray over the inner square, from cell to cell. @param k one of the places outside instead, or -1 @param note where to write what it meets: the roof times 8 and its layer, or -1 for the ground and -2 for a tree, then the wall or -1, and the roof before that wall @param to how far to look @return meters to what it meets, or minus the meters to where it leaves the square */
    static float march(FloatArray view, int k, FloatArray high, FloatArray ground, IntArray things, IntArray shapes, FloatArray forms, IntArray photo, FloatArray note, int id, int t0, float ox, float oy, float oz, float dx, float dy, float dz, float from, float to) {
        int world = k >= 0 ? OUTSIDE : (t0 == TIME ? 0 : 1);
        int cells = world * CELLS;
        int smalls = BLOCKS + world * SMALL * SMALL;
        int bigs = HUGE + world * BIG * BIG;
        int here = k >= 0 ? CELLS : 0; // where the ground and the trees begin
        float reach = k >= 0 ? view.get(t0 + DAY) : view.get(t0 + REACH);
        float most = k >= 0 ? TOP : view.get(HIGHEST);
        float x0 = east(k, ox);
        float y0 = south(k, oy);
        float left = k < 0 ? 1f : ASIDE + 3f + k * NEXT;
        float up = k < 0 ? 1f : ASIDE + 3f;
        float wide = k < 0 ? SIDE - 2f : AROUND - 6f;
        float ey = -dy;
        float t = from;
        float found = 0f;
        int state = 0;
        for (int i = 0; i < 3000 && state == 0; i++) {
            float x = x0 + t * dx;
            float y = y0 + t * ey;
            float z = oz + t * dz;
            if (x < left || y < up || x > left + wide || y > up + wide || (z > most && dz >= 0f) || t > to) {
                state = 2;
            } else {
                float out = leave(x, y, dx, ey, 64f);
                float low = TornadoMath.min(z, z + out * dz);
                if (low <= high.get(bigs + ((int) y / 64) * BIG + (int) x / 64)) {
                    out = leave(x, y, dx, ey, 8f);
                    low = TornadoMath.min(z, z + out * dz);
                    if (low <= high.get(smalls + ((int) y / 8) * SMALL + (int) x / 8)) {
                        out = leave(x, y, dx, ey, 1f);
                        low = TornadoMath.min(z, z + out * dz);
                        int cell = (int) y * SIDE + (int) x;
                        if (low <= high.get(cells + cell) + 0.3f) { // the ground may be a little higher at the edge of the cell
                            float best = NEVER;
                            float a = z - height(ground, here, SIDE, x, y);
                            float b = z + out * dz - height(ground, here, SIDE, x + out * dx, y + out * ey);
                            if (a <= 0f || b <= 0f) {
                                best = a <= 0f ? t : t + out * a / (a - b);
                                note.set(3 * id, -1f);
                            }
                            for (int layer = k < 0 ? 0 : LAYERS; layer < (k < 0 ? LAYERS : SETS); layer++) {
                                if (layer == LAYERS || shown(view, t0, layer)) {
                                    best = TornadoMath.min(best, meet(view, shapes, forms, note, id, t0, layer, cell, x0, y0, oz, dx, ey, dz, t, t + out, best));
                                }
                            }
                            int thing = things.get(here + cell);
                            if (reach > 0f && (thing & 1023) > 0 && ((thing >> 26) & 1) == 0) {
                                for (int j = 0; j < 4; j++) {
                                    float s = t + (j + 0.5f) / 4f * out;
                                    if (s < best && leaf(things, photo, k >= 0, reach, x0 + s * dx, y0 + s * ey, oz + s * dz - ground.get(here + cell))) {
                                        best = s;
                                        note.set(3 * id, -2f);
                                    }
                                }
                            }
                            if (best < NEVER) {
                                state = 1;
                                found = best;
                            }
                        }
                    }
                }
                t += out;
            }
        }
        return state == 1 ? TornadoMath.max(found, 1e-3f) : -t;
    }

    /** Follows a ray over the land around. @param to where it stops looking @return meters, or minus one if it meets nothing */
    static float beyond(FloatArray far, float ox, float oy, float oz, float dx, float dy, float dz, float from, float to, float today) {
        float half = FAR * CELL / 2f;
        float x0 = (ox + half) / CELL;
        float y0 = (half - oy) / CELL;
        float t = from;
        float last = from;
        float found = -1f;
        int state = 0;
        for (int i = 0; i < 1100 && state == 0; i++) {
            float x = x0 + t * dx / CELL;
            float y = y0 - t * dy / CELL;
            float z = oz + t * dz;
            if (t > to || x < 1f || y < 1f || x > FAR - 1f || y > FAR - 1f || (z > TOP && dz >= 0f)) {
                state = 2;
            } else {
                float over = z - land(far, x, y, today);
                if (over <= 0f) {
                    state = 1;
                } else {
                    last = t;
                    t += TornadoMath.max(TornadoMath.max(5f, 0.004f * t), TornadoMath.max(0.5f * (z - TOP), 0.7f * (over - 50f))); // few houses there are higher than 50 meters
                }
            }
        }
        if (state == 1) {
            float a = last;
            float b = t;
            for (int k = 0; k < 7; k++) {
                float m = 0.5f * (a + b);
                if (oz + m * dz <= land(far, x0 + m * dx / CELL, y0 - m * dy / CELL, today)) {
                    b = m;
                } else {
                    a = m;
                }
            }
            found = b;
        }
        return found;
    }

    /** The satellite sees some roofs and fields nearly white. */
    static float calm(float v) {
        return 0.8f * v / (1f + 1.1f * v * v);
    }

    /** One color of a picture, as light. @param from where it begins @param shift 16 for red, 8 for green, 0 for blue */
    static float photo(IntArray map, int from, int wide, float x, float y, int shift) {
        float v = shade(map, from, wide, wide, x, y, shift);
        return v * v;
    }

    static float shade(IntArray map, int from, int wide, int tall, float x, float y, int shift) {
        float gx = TornadoMath.max(0f, TornadoMath.min(wide - 1.01f, x - 0.5f));
        float gy = TornadoMath.max(0f, TornadoMath.min(tall - 1.01f, y - 0.5f));
        int ix = (int) gx;
        int iy = (int) gy;
        float fx = gx - ix;
        float fy = gy - iy;
        int at = from + iy * wide + ix;
        float a = ((map.get(at) >> shift) & 255) * (1f - fx) + ((map.get(at + 1) >> shift) & 255) * fx;
        float b = ((map.get(at + wide) >> shift) & 255) * (1f - fx) + ((map.get(at + wide + 1) >> shift) & 255) * fx;
        return (a * (1f - fy) + b * fy) / 255f;
    }

    /** How white the old plans are there. The first three are in the colors of the first map, 1889 above them, 1955 above the colors of the second map. */
    static float maps(FloatArray view, int t, IntArray map, int wide, int later, float x, float y) {
        float white = 0f;
        float all = 0f;
        for (int k = 0; k < 3 + later; k++) {
            float is = view.get(t + INK + k);
            if (is > 0f) {
                float one = shade(map, k == 4 ? wide * wide : 0, wide, wide, x, y, k < 3 ? 16 - 8 * k : 24);
                white += is * (k == 2 ? one * one * one : (k > 2 ? one * one : one)); // some are printed in fine lines
                all += is;
            }
        }
        return all > 0f ? white + 1f - all : 1f;
    }

    static int pack(float r, float g, float b, float extra) {
        return (int) (255f * TornadoMath.sqrt(clamp(r))) << 16 | (int) (255f * TornadoMath.sqrt(clamp(g))) << 8 | (int) (255f * TornadoMath.sqrt(clamp(b))) | (int) (127f * clamp(extra)) << 24;
    }

    static float open(int color, int shift) {
        float v = ((color >> shift) & 255) / 255f;
        return v * v;
    }

    /** A line of a width in a pattern, soft where the pixels are large. */
    static float band(float v, float from, float to, float soft) {
        return clamp((v - from) / soft + 0.5f) * clamp((to - v) / soft + 0.5f);
    }

    /** A wall without windows, of bricks. @param u meters along the wall @param v meters above the ground @param plot a number for the house @param pixel meters of a pixel */
    static int blank(float u, float v, float plot, float pixel) {
        float tone = (0.78f + 0.44f * plot) * (0.80f + 0.30f * noise(u * 0.35f, v * 0.25f + plot * 50f));
        float r = 0.30f * tone;
        float g = 0.150f * tone;
        float b = 0.105f * tone;
        float near = 1f - smooth(0.012f, 0.045f, pixel);
        if (near > 0f) { // bricks of 22 by 7 cm
            float row = v / 0.075f;
            float along = u / 0.225f + 0.5f * part(TornadoMath.floor(row) * 0.5f);
            float joint = 1f - band(part(row), 0.1f, 0.9f, 0.12f) * band(part(along), 0.04f, 0.96f, 0.05f);
            float one = 0.8f + 0.4f * hash((int) TornadoMath.floor(along), (int) TornadoMath.floor(row));
            r = mix(r, mix(r * one, 0.22f, joint * 0.7f), near);
            g = mix(g, mix(g * one, 0.19f, joint * 0.7f), near);
            b = mix(b, mix(b * one, 0.16f, joint * 0.7f), near);
        }
        return pack(r, g, b, 0f);
    }

    /** All four numbers of a place in a picture of a wall. @param from where it begins */
    static int tap(IntArray walls, int from, int wide, int tall, float x, float y) {
        float gx = TornadoMath.max(0f, TornadoMath.min(wide - 1.01f, x * wide - 0.5f));
        float gy = TornadoMath.max(0f, TornadoMath.min(tall - 1.01f, y * tall - 0.5f));
        int ix = (int) gx;
        int iy = (int) gy;
        float fx = gx - ix;
        float fy = gy - iy;
        int at = from + iy * wide + ix;
        int a = walls.get(at);
        int b = walls.get(at + 1);
        int c = walls.get(at + wide);
        int d = walls.get(at + wide + 1);
        int all = 0;
        for (int shift = 0; shift < 32; shift += 8) {
            float up = ((a >> shift) & 255) * (1f - fx) + ((b >> shift) & 255) * fx;
            float down = ((c >> shift) & 255) * (1f - fx) + ((d >> shift) & 255) * fx;
            all |= (int) (up * (1f - fy) + down * fy + 0.5f) << shift;
        }
        return all;
    }

    /** Which wall a house of an old plan may have had: timber in 1650, later bricks, black from the smoke, and mills. @param q a number for the house */
    static int oldWall(int plan, float high, float q) {
        int two = q > 0.5f ? 1 : 0;
        int six = (int) (part(q * 7.7f) * 5.99f);
        int is = 6 + two;
        if (plan == 0) {
            is = 20 + two;
        } else if (high < 6.3f) {
            is = 2 + two;
        } else if (high > 11.5f && plan < 3) {
            is = 12 + two;
        } else if (high > 11.5f && plan == 3) {
            is = six < 2 ? 12 + six : (six < 4 ? six - 2 : 12 + six);
        } else if (high > 11.5f) {
            is = six < 2 ? six : 14 + six;
        }
        return is;
    }

    /** A wall gets a whole number of windows, so none is cut at a corner. @param u meters along the wall @param run how long it is @return meters along its picture */
    static float fitted(IntArray walls, int k, float u, float run) {
        float many = walls.get(k * FACTS + 5);
        float bay = walls.get(k * FACTS) / 1000f / many;
        float bays = TornadoMath.max(1f, TornadoMath.floor(run / bay + 0.5f));
        float before = TornadoMath.floor(0.5f * (many - bays)); // the middle of the picture is in the middle of the wall
        return u * bays * bay / run + (before + (before < 0f ? many * TornadoMath.floor(1f - before / many) : 0f)) * bay;
    }

    /** How much its storeys are stretched so that a whole number fits. @param high how high the wall is */
    static float stretched(IntArray walls, int k, float high) {
        float ends = (walls.get(k * FACTS + 1) + walls.get(k * FACTS + 3)) / 1000f;
        float floor = walls.get(k * FACTS + 2) / 1000f;
        float floors = TornadoMath.max(0f, TornadoMath.floor((high - ends) / floor + 0.5f));
        return TornadoMath.max(0.7f, TornadoMath.min(1.35f, high / (ends + floors * floor)));
    }

    /** How far a place of a wall stands out, from 0 to 1. */
    static float out(IntArray walls, int from, int wide, int tall, float x, float y) {
        float gx = TornadoMath.max(0f, TornadoMath.min(wide - 1.01f, part(x) * wide - 0.5f));
        float gy = TornadoMath.max(0f, TornadoMath.min(tall - 1.01f, y * tall - 0.5f));
        int ix = (int) gx;
        int iy = (int) gy;
        float fx = gx - ix;
        float fy = gy - iy;
        int at = from + iy * wide + ix;
        float a = (walls.get(at) & 255) * (1f - fx) + (walls.get(at + 1) & 255) * fx;
        float b = (walls.get(at + wide) & 255) * (1f - fx) + (walls.get(at + wide + 1) & 255) * fx;
        return (a * (1f - fy) + b * fy) / 255f;
    }

    /** What is in one place of a wall. Its picture has the ground floor, some storeys that repeat, and the crown. @param k which wall @param u meters along the picture @param w meters above the ground, and top how high the wall is, both as if it was not stretched @param note where to write how much of the sun comes there, how much of the sky, and which way it is turned @param right, up how far a ray goes to the side for each meter into the wall, and the same for the sun if it shines there @return the color, and behind it how much light falls through at night */
    static int skin(IntArray walls, FloatArray note, int id, int k, float u, float w, float top, float pixel, float right, float up, boolean sunny, float sunRight, float sunUp) {
        float wide = walls.get(k * FACTS) / 1000f;
        float base = walls.get(k * FACTS + 1) / 1000f;
        float floor = walls.get(k * FACTS + 2) / 1000f;
        float crown = walls.get(k * FACTS + 3) / 1000f;
        float many = walls.get(k * FACTS + 4);
        float all = base + many * floor + crown;
        float y = w;
        if (top > base + 0.6f * crown && top < NEVER) { // the highest storeys are stretched a little, so none is cut
            float floors = TornadoMath.max(0f, TornadoMath.floor((top - base - crown) / floor + 0.5f));
            float even = base + TornadoMath.max(0f, floors - 2f) * floor;
            float whole = base + floors * floor + crown;
            w = w > even ? even + (w - even) * (whole - even) / (top - even) : w;
            top = whole;
        }
        if (top >= base + crown && w > top - crown) {
            y = all - TornadoMath.max(0f, top - w);
        } else if (w > base) {
            float m = (w - base) / floor;
            y = base + (m - many * TornadoMath.floor(m / many)) * floor;
        }
        float px = part(u / wide);
        float py = 1f - y / all;
        float strong = walls.get(k * FACTS + HAS_DEEP) / 100f * (1f - smooth(0.07f, 0.16f, pixel));
        float sun = 1f;
        float open = 1f;
        float turned = 128 * 256 + 128;
        float colorX = px;
        float colorY = py;
        if (strong > 0f) {
            int size = pixel < 0.035f ? 0 : (pixel < 0.07f ? 1 : 2);
            int dw = DEEP_W >> size;
            int dh = DEEP_H >> size;
            int at = walls.get(k * FACTS + DEEP_FROM) + (size > 0 ? DEEP_W * DEEP_H : 0) + (size > 1 ? DEEP_W * DEEP_H / 4 : 0);
            float deep = DEPTH * strong;
            float stepX = right * deep / wide;
            float stepY = -up * deep / all;
            // the ray goes into the wall until it is behind its surface
            int steps = 4 + (int) TornadoMath.min(8f, 2f * (TornadoMath.abs(right) + TornadoMath.abs(up)));
            float last = 0f;
            boolean go = out(walls, at, dw, dh, px, py) < 1f;
            float in = 0f;
            for (int i = 1; i <= steps && go; i++) {
                float f = (float) i / steps;
                float now = 1f - out(walls, at, dw, dh, px + f * stepX, py + f * stepY) - f;
                if (now <= 0f || i == steps) {
                    in = f;
                    go = false;
                } else {
                    last = f;
                }
            }
            for (int i = 0; i < 5; i++) { // and then exactly there
                float f = 0.5f * (last + in);
                if (1f - out(walls, at, dw, dh, px + f * stepX, py + f * stepY) - f <= 0f) {
                    in = f;
                } else {
                    last = f;
                }
            }
            px = part(px + in * stepX);
            py = TornadoMath.max(0f, TornadoMath.min(1f, py + in * stepY));
            int there = tap(walls, at, dw, dh, px, py);
            float stands = (there & 255) / 255f;
            float sideways = (((there >> 8) & 255) - 128f) / 127f;
            float upward = (((there >> 16) & 255) - 128f) / 127f;
            if (sideways * sideways + upward * upward > 0.3f && in > 0f) { // the side of an opening looks like the wall around it
                float away = 0.045f / TornadoMath.max(0.045f, TornadoMath.sqrt(right * right + up * up));
                colorX = part(px + away * right / wide);
                colorY = TornadoMath.max(0f, TornadoMath.min(1f, py - away * up / all));
            } else {
                colorX = px;
                colorY = py;
            }
            open = 1f - strong * clamp(1.5f * (((there >> 24) & 255) / 255f - stands));
            turned = ((there >> 8) & 255) * 256f + ((there >> 16) & 255);
            if (sunny) { // what stands out throws a shadow
                for (int i = 1; i <= 6; i++) {
                    float f = i / 6f * (1f - stands);
                    float above = stands + f + 0.03f - out(walls, at, dw, dh, px + f * sunRight * deep / wide, py - f * sunUp * deep / all);
                    sun = TornadoMath.min(sun, clamp(1f + above * 9f));
                }
                sun = mix(1f, sun, strong);
            }
        }
        note.set(3 * id, sun);
        note.set(3 * id + 1, open);
        note.set(3 * id + 2, turned);
        float level = TornadoMath.max(0f, TornadoMath.min(LEVELS - 1.01f, TornadoMath.log(TornadoMath.max(1f, 0.75f * pixel * TornadoMath.max(WALL_W / wide, WALL_H / all))) * 1.4427f));
        int l = (int) level;
        int from = WALLS * FACTS + k * wallSize();
        for (int i = 0; i < l; i++) {
            from += (WALL_W >> i) * (WALL_H >> i);
        }
        int a = tap(walls, from, WALL_W >> l, WALL_H >> l, colorX, colorY);
        int b = tap(walls, from + (WALL_W >> l) * (WALL_H >> l), WALL_W >> (l + 1), WALL_H >> (l + 1), colorX, colorY);
        float f = level - l;
        int is = 0;
        for (int shift = 0; shift < 32; shift += 8) {
            is |= (int) (((a >> shift) & 255) * (1f - f) + ((b >> shift) & 255) * f + 0.5f) << shift;
        }
        return is;
    }

    /** The middle color of a wall, for low steps in a roof and gables. */
    static int plain(IntArray walls, int k) {
        int from = WALLS * FACTS + k * wallSize();
        for (int i = 0; i < LEVELS - 1; i++) {
            from += (WALL_W >> i) * (WALL_H >> i);
        }
        float r = 0f;
        float g = 0f;
        float b = 0f;
        for (int i = 0; i < 16; i++) {
            int c = tap(walls, from, WALL_W >> (LEVELS - 1), WALL_H >> (LEVELS - 1), (i % 4 + 0.5f) / 4f, (i / 4 + 0.5f) / 4f);
            r += ((c >> 16) & 255) / 16f;
            g += ((c >> 8) & 255) / 16f;
            b += (c & 255) / 16f;
        }
        return (int) r << 16 | (int) g << 8 | (int) b;
    }

    /** Numbers of one wall in all its sizes. */
    static int wallSize() {
        return WALL_W * WALL_H * 341 / 256;
    }

    /** Which windows have light at night. */
    static float lit(IntArray walls, int k, float u, float v, float plot) {
        float base = walls.get(k * FACTS + 1) / 1000f;
        float bay = walls.get(k * FACTS) / 1000f / walls.get(k * FACTS + 5);
        int story = v < base ? 0 : 1 + (int) ((v - base) / (walls.get(k * FACTS + 2) / 1000f));
        float h = hash((int) TornadoMath.floor(u / bay) + (int) (plot * 9999f), story);
        return h > (story == 0 ? 0.35f : 0.58f) ? 0.45f + 0.55f * part(h * 17f) : 0f;
    }

    static void draw(KernelContext ctx, FloatArray view, FloatArray high, FloatArray ground, IntArray things, IntArray shapes, FloatArray forms, IntArray photo, IntArray walls, FloatArray far, IntArray farPhoto, IntArray sheet, FloatArray light, FloatArray depth, FloatArray matte) {
        int turn = ctx.globalIdx;
        int wide = (int) view.get(WIDE);
        int tall = (int) view.get(TALL);
        int square = turn / 64; // each group draws a square of 8 x 8, because rays beside each other meet the same things
        int id = (square / (wide / 8) * 8 + turn % 64 / 8) * wide + square % (wide / 8) * 8 + turn % 8;
        if (turn < wide * tall) {
            float ox = view.get(0);
            float oy = view.get(1);
            float oz = view.get(2);
            float focal = view.get(12);
            float px = id % wide + 0.5f + view.get(14);
            float py = id / wide + 0.5f + view.get(15);
            float sx = (px - wide / 2f) / focal;
            float sy = (tall / 2f + view.get(13) - py) / (focal * view.get(STRETCH));
            float dx = view.get(9) + sx * view.get(3) + sy * view.get(6);
            float dy = view.get(10) + sx * view.get(4) + sy * view.get(7);
            float dz = view.get(11) + sx * view.get(5) + sy * view.get(8);
            float one = 1f / TornadoMath.sqrt(dx * dx + dy * dy + dz * dz);
            dx *= one;
            dy *= one;
            dz *= one;
            float ahead = one;
            float lx = view.get(22);
            float ly = view.get(23);
            float lz = view.get(24);
            float night = view.get(25);
            float built = view.get(30);

            // the window into another time
            int lens = (int) view.get(26);
            float rim = 1e6f;
            if (lens == 1) {
                rim = view.get(27) - px;
            } else if (lens == 2) {
                rim = TornadoMath.sqrt((px - view.get(27)) * (px - view.get(27)) + (py - view.get(28)) * (py - view.get(28))) - view.get(29);
            }
            int t0 = lens > 0 && rim < 0f ? OTHER : TIME;
            float reach = view.get(t0 + REACH);
            float day = view.get(t0 + DAY);
            float lights = view.get(t0 + YEAR) > 174.5f && view.get(t0 + YEAR) < 180.2f ? 0f : 1f; // all windows and streets were dark in the war

            float allR = 0f;
            float allG = 0f;
            float allB = 0f;
            float share = 1f; // of what the next ray sees
            float first = 0f;
            float matteR = 0f; // how much of the light of the sky and the other houses this place gives back
            float matteG = 0f;
            float matteB = 0f;
            float faces = 0f;
            float way = 0f; // so far the ray has come
            for (int bounce = 0; bounce < 2 && share > 0.015f; bounce++) {
                // over the land around until the inner square, over that, and over the land behind it
                float in = enter(ox, oy, dx, dy, HALF - 1.5f);
                int near = 0;
                int k0 = -1; // which of the places outside
                float outside = NEVER;
                for (int k = 0; k < 3; k++) {
                    float a = day > 0f ? enter(ox - placeX(k), oy - placeY(k), dx, dy, AROUND / 2f - 3.5f) : NEVER;
                    if (a < outside) {
                        a = march(view, k, high, ground, things, shapes, forms, photo, light, id, t0, ox, oy, oz, dx, dy, dz, a + 0.02f, outside);
                        if (a > 0f) {
                            outside = a;
                            k0 = k;
                        }
                    }
                }
                float t = in > 0f ? beyond(far, ox, oy, oz, dx, dy, dz, 1f, TornadoMath.min(in, outside), day) : -1f;
                if (t < 0f && in < outside) {
                    t = march(view, -1, high, ground, things, shapes, forms, photo, light, id, t0, ox, oy, oz, dx, dy, dz, in + (in > 0f ? 0.5f : 0.02f), outside);
                    near = 1;
                    if (t <= 0f) {
                        near = 0;
                        t = beyond(far, ox, oy, oz, dx, dy, dz, TornadoMath.max(1f, -t), outside, day);
                    }
                }
                if (t < 0f && k0 >= 0) {
                    t = outside;
                    near = 2;
                }
                k0 = near == 2 ? k0 : -1;

                // the sky: paper, the smoke of the mills, or the blue of today with its clouds, or the night
                float up = clamp(dz * 2.2f);
                float smoke = built * (1f - day);
                float hazeR = mix(mix(0.74f, 0.50f, smoke), 0.60f, day);
                float hazeG = mix(mix(0.66f, 0.45f, smoke), 0.68f, day);
                float hazeB = mix(mix(0.52f, 0.37f, smoke), 0.76f, day);
                float r = mix(hazeR, mix(mix(0.60f, 0.36f, smoke), 0.13f, day), up);
                float g = mix(hazeG, mix(mix(0.54f, 0.36f, smoke), 0.29f, day), up);
                float b = mix(hazeB, mix(mix(0.44f, 0.36f, smoke), 0.60f, day), up);
                if (dz > 0.01f) {
                    float cx = dx / (dz + 0.12f);
                    float cy = dy / (dz + 0.12f);
                    float cloud = 0.5f * noise(cx * 1.3f + 7f, cy * 1.3f) + 0.27f * noise(cx * 3.1f, cy * 3.1f + 3f) + 0.15f * noise(cx * 7f + 5f, cy * 7f) + 0.08f * noise(cx * 15f, cy * 15f);
                    float is = smooth(0.42f, 0.72f, cloud) * TornadoMath.max(day, built) * smooth(0.01f, 0.15f, dz);
                    float white = mix(0.42f, 0.88f, day) * (0.75f + 0.5f * smooth(0.75f, 0.45f, cloud));
                    r = mix(r, white, is * 0.8f);
                    g = mix(g, white * 0.99f, is * 0.8f);
                    b = mix(b, white * mix(0.86f, 1f, day), is * 0.8f);
                }
                float toward = TornadoMath.max(0f, dx * lx + dy * ly + dz * lz);
                float glow = TornadoMath.pow(toward, 24f) * 0.35f * TornadoMath.max(built, day);
                r += glow;
                g += glow * 0.85f;
                b += glow * 0.6f;
                if (night > 0f) { // after sunset the west still glows
                    float west = TornadoMath.exp(-TornadoMath.max(0f, dz) * 6f) * (0.5f - 0.5f * dx);
                    float star = dz > 0.1f && hash((int) (dx / (dz + 0.3f) * 400f) + 9000, (int) (dy / (dz + 0.3f) * 400f) + 9000) > 0.9985f ? 0.5f : 0f;
                    float dark = 0.05f + 0.35f * r;
                    r = mix(r, 0.020f + 0.55f * west * dark + 0.05f * dark + star, night);
                    g = mix(g, 0.030f + 0.27f * west * dark + 0.07f * dark + star, night);
                    b = mix(b, 0.075f + 0.19f * west * dark + 0.12f * dark + star, night);
                    hazeR = mix(hazeR, 0.16f, night);
                    hazeG = mix(hazeG, 0.12f, night);
                    hazeB = mix(hazeB, 0.14f, night);
                }

                float mirror = 0f;
                float nx = 0f;
                float ny = 0f;
                float nz = 1f;
                if (t > 0f) {
                    float x = ox + t * dx;
                    float y = oy + t * dy;
                    float z = oz + t * dz;
                    float pixel = (way + t) / focal;
                    float now = day; // how much of today is here
                    float real = TornadoMath.max(built, day);
                    float white = 1f;
                    float shine = 0f; // its own light
                    int kind = GROUND;
                    float floor = z;
                    float wallish = 0f;
                    float open = 1f; // how much a place in a wall sees of the sky, and of the sun
                    float sunny = 1f;
                    float leanX = 0f; // how the stones of a wall are turned
                    float leanY = 0f;
                    float leanZ = 0f;
                    if (near > 0) {
                        float cx = east(k0, x);
                        float cy = south(k0, y);
                        int here = k0 >= 0 ? CELLS : 0;
                        int met = (int) light.get(3 * id);
                        int wall = (int) light.get(3 * id + 1);
                        int before = (int) light.get(3 * id + 2);
                        int layer = met < 0 ? 0 : met % SETS;
                        int roof = met < 0 ? 0 : met / SETS;
                        floor = height(ground, here, SIDE, cx, cy);
                        now = k0 >= 0 ? 1f : arrived(things.get(TornadoMath.max(0, TornadoMath.min(SIDE - 1, (int) cy)) * SIDE + TornadoMath.max(0, TornadoMath.min(SIDE - 1, (int) cx))), reach);
                        if (met == -2) {
                            kind = TREE;
                        } else if (met >= 0) {
                            kind = layer == LAYERS ? NOW : layer > 2 ? OLD + layer - 3 : (layer == 1 ? GONE : (layer == 2 ? NEW : (forms.get(roof * ROOF + 14) > 0f ? DATED : NOW)));
                            now = kind == DATED || kind >= OLD ? now : 1f;
                        }
                        real = TornadoMath.max(built, now);
                        white = maps(view, t0, photo, PHOTO, 2, 2f * cx, 2f * cy);
                        float mr = photo(photo, PIXELS, PHOTO, 2f * cx, 2f * cy, 16);
                        float mg = photo(photo, PIXELS, PHOTO, 2f * cx, 2f * cy, 8);
                        float mb = photo(photo, PIXELS, PHOTO, 2f * cx, 2f * cy, 0);
                        if (kind == GROUND && k0 >= 0) {
                            nx = (height(ground, here, SIDE, cx - 1f, cy) - height(ground, here, SIDE, cx + 1f, cy)) / 2f;
                            ny = (height(ground, here, SIDE, cx, cy + 1f) - height(ground, here, SIDE, cx, cy - 1f)) / 2f;
                            one = 1f / TornadoMath.sqrt(1f + nx * nx + ny * ny);
                            nx *= one;
                            ny *= one;
                            nz = one;
                            int from = 2 * FAR * FAR + 4 * k0 * AROUND * AROUND;
                            float ax = 2f * (cx - ASIDE - k0 * NEXT);
                            float ay = 2f * (cy - ASIDE);
                            float grain = 0.88f + 0.24f * noise(x * 1.7f + 9000f, y * 1.7f + 9000f);
                            r = photo(farPhoto, from, 2 * AROUND, ax, ay, 16) * 1.1f * grain;
                            g = photo(farPhoto, from, 2 * AROUND, ax, ay, 8) * 1.1f * grain;
                            b = photo(farPhoto, from, 2 * AROUND, ax, ay, 0) * 1.1f * grain;
                            shine = lights * night * 0.02f;
                        } else if (kind == GROUND) {
                            float e = TornadoMath.max(0.7f, pixel);
                            nx = (height(ground, 0, SIDE, cx - e, cy) - height(ground, 0, SIDE, cx + e, cy)) / (2f * e);
                            ny = (height(ground, 0, SIDE, cx, cy + e) - height(ground, 0, SIDE, cx, cy - e)) / (2f * e);
                            one = 1f / TornadoMath.sqrt(1f + nx * nx + ny * ny);
                            nx *= one;
                            ny *= one;
                            nz = one;
                            float grain = 0.85f + 0.3f * noise(x * 1.7f + 5000f, y * 1.7f + 5000f);
                            float fine = 1f - smooth(0.01f, 0.05f, pixel);
                            float water = smooth(0.03f, 0.09f, mb - mr);
                            float green = smooth(0.02f, 0.07f, mg - mb) * smooth(0.02f, 0.05f, mg - mr);
                            float road = 0.25f * edge(photo, 3 * PIXELS, 24, cx, cy); // stored four times finer
                            float curb = TornadoMath.max(0.04f, pixel);
                            // today: asphalt, curbs, yellow lines, slabs of stone
                            float is = clamp(0.5f - road / curb);
                            float slab = 1f - fine * 0.35f * (1f - band(part((x + 5000f) / 0.6f), 0.03f, 0.97f, 0.05f) * band(part((y + 5000f) / 0.6f), 0.03f, 0.97f, 0.05f));
                            float stone = 0.30f * slab * grain * (0.9f + 0.2f * hash((int) ((x + 5000f) / 0.6f), (int) ((y + 5000f) / 0.6f)) * fine);
                            float tr = mix(stone, mr * 0.55f, 0.25f);
                            float tg = mix(stone * 0.97f, mg * 0.55f, 0.25f);
                            float tb = mix(stone * 0.90f, mb * 0.55f, 0.25f);
                            float tar = 0.085f * grain * (1f + 0.5f * fine * (hash((int) ((x + 5000f) * 40f), (int) ((y + 5000f) * 40f)) - 0.5f));
                            tr = mix(tr, tar, is);
                            tg = mix(tg, tar, is);
                            tb = mix(tb, tar * 1.05f, is);
                            float line = TornadoMath.max(band(road, -0.38f, -0.28f, curb), band(road, -0.62f, -0.52f, curb)) * (1f - smooth(0.05f, 0.2f, pixel));
                            tr = mix(tr, 0.55f, line * 0.8f);
                            tg = mix(tg, 0.40f, line * 0.8f);
                            tb = mix(tb, 0.05f, line * 0.8f);
                            float rand = band(road, 0f, 0.16f, curb);
                            tr = mix(tr, 0.36f, rand);
                            tg = mix(tg, 0.35f, rand);
                            tb = mix(tb, 0.32f, rand);
                            float grass = (0.7f + 0.6f * noise(x * 6f + 9000f, y * 6f + 9000f)) * grain;
                            tr = mix(tr, 0.085f * grass, green);
                            tg = mix(tg, 0.135f * grass, green);
                            tb = mix(tb, 0.035f * grass, green);
                            // 1850: small paving stones, with the ink of the map
                            float row = TornadoMath.floor((y + 5000f) / 0.13f);
                            float sett = (x + 5000f) / 0.21f + 0.5f * part(row * 0.5f);
                            float joint = band(part(sett), 0.07f, 0.93f, 0.1f) * band(part((y + 5000f) / 0.13f), 0.1f, 0.9f, 0.14f);
                            float pave = mix(1f, (0.45f + 0.55f * joint) * (0.8f + 0.4f * hash((int) sett, (int) row)), fine);
                            float mud = 0.25f * grain * pave * (0.45f + 0.55f * white);
                            float pr = mix(0.035f, 0.80f, white);
                            float pg = mix(0.026f, 0.72f, white);
                            float pb = mix(0.020f, 0.55f, white);
                            pr = mix(pr, mud * 1.05f, built);
                            pg = mix(pg, mud * 0.96f, built);
                            pb = mix(pb, mud * 0.82f, built);
                            float wet = water * TornadoMath.max(now, built);
                            r = mix(mix(pr, tr, now), 0.025f, wet);
                            g = mix(mix(pg, tg, now), 0.040f, wet);
                            b = mix(mix(pb, tb, now), 0.042f, wet);
                            float puddle = smooth(0.45f, 0.75f, noise(x * 0.23f + 700f, y * 0.23f + 700f)) * (1f - green);
                            float damp = (1f - green) * (1f - wet) * real * (1f - night) * (1f - smooth(60f, 140f, way + t)) * smooth(0.68f, 0.76f, 0.7f * noise(x * 0.31f + 900f, y * 0.31f + 900f) + 0.3f * noise(x * 1.7f + 900f, y * 1.7f + 900f)); // it often rains here
                            r *= 1f - 0.45f * damp;
                            g *= 1f - 0.45f * damp;
                            b *= 1f - 0.42f * damp;
                            mirror = wet * 0.75f + (1f - wet) * real * night * (0.12f + 0.45f * puddle) + damp * (0.04f + 0.6f * TornadoMath.pow(1f - TornadoMath.abs(dz), 4f));
                            if (wet > 0.3f) {
                                nx = 0.02f * (noise(x * 1.1f, y * 2.3f) - 0.5f);
                                ny = 0.02f * (noise(x * 2.1f + 40f, y * 1.3f) - 0.5f);
                                nz = 1f;
                            }
                            shine = lights * night * real * 0.05f * clamp(1.2f - 0.12f * edge(photo, 3 * PIXELS, 0, cx, cy));
                        } else if (kind == TREE) {
                            float tone = hash((int) (x * 2.2f) + 9000, (int) (y * 2.2f) + 9000);
                            r = 0.13f + 0.07f * tone;
                            g = 0.15f + 0.08f * tone;
                            b = 0.065f;
                            nx = lx * 0.6f + 0.4f * (hash((int) (x * 2.2f) + 77, (int) (z * 2.2f)) - 0.5f);
                            ny = ly * 0.6f;
                            nz = 0.75f;
                        } else {
                            boolean then = kind >= OLD;
                            int plan = kind - OLD;
                            int r0 = roof * ROOF;
                            float is = stands(view, forms, t0, layer, roof);
                            float above = z - forms.get(r0 + 12);
                            float eaves = forms.get(r0 + 8) * is;
                            int name = (int) forms.get(r0 + 10);
                            float plot = (name & 63) / 64f;
                            int look = name >> 6;
                            int skin = then ? oldWall(plan, forms.get(r0 + 8), plot) : TornadoMath.max(0, (int) forms.get(r0 + 9) - 1);
                            if (kind == GONE) {
                                skin = plot > 0.5f ? 14 : 1;
                            }
                            float lr;
                            float lg;
                            float lb;
                            if (wall >= 0) {
                                int w = shapes.get(2) + wall * WALL;
                                float ax = forms.get(w);
                                float ay = forms.get(w + 1);
                                float bx = forms.get(w + 2) - ax;
                                float by = forms.get(w + 3) - ay;
                                float size = bx * bx + by * by;
                                one = 1f / TornadoMath.sqrt(size);
                                nx = -by * one; // looks away from the house, to where the ray comes from
                                ny = -bx * one;
                                nz = 0f;
                                if (nx * dx + ny * dy > 0f) {
                                    nx = -nx;
                                    ny = -ny;
                                }
                                wallish = 1f;
                                float run = forms.get(w + 6);
                                float u = mix(forms.get(w + 4), forms.get(w + 5), clamp(((cx - ax) * bx + (cy - ay) * by) / size));
                                if ((bx * -ny - by * nx) * (forms.get(w + 5) - forms.get(w + 4)) < 0f) { // always from left to right
                                    u = run - u;
                                }
                                float v = TornadoMath.max(0f, above) / TornadoMath.max(0.05f, is);
                                eaves = forms.get(r0 + 8);
                                float facing = TornadoMath.abs(dx * nx + dy * ny);
                                float step = before > 0 && stands(view, forms, t0, layer, before) > 0.5f ? eaves - over(forms, before, cx, cy) + forms.get(r0 + 12) - forms.get(before * ROOF + 12) : NEVER;
                                float bay = walls.get(skin * FACTS) / 1000f / walls.get(skin * FACTS + 5);
                                boolean blank = then && step < NEVER; // a wall that stands above the house next to it
                                boolean leaning = !then && forms.get(r0 + 11) - eaves > 4.5f; // a high wall under a sloping edge has storeys up to the edge
                                boolean simple = !blank && ((v > eaves + 0.05f && !leaning) || step < TornadoMath.min(4.5f, walls.get(skin * FACTS + 3) / 1000f + 0.6f * walls.get(skin * FACTS + 2) / 1000f));
                                float stretch = stretched(walls, skin, forms.get(r0 + 16));
                                float along = run < 0.55f * bay ? u - 0.5f * run + walls.get(skin * FACTS) / 1000f : fitted(walls, skin, u, run); // a narrow wall is only a pier
                                int color;
                                if (blank) {
                                    color = blank(u + 5000f, v, plot, pixel);
                                } else if (simple) {
                                    color = plain(walls, skin);
                                } else {
                                    float into = 1f / TornadoMath.max(0.12f, facing);
                                    float sunInto = nx * lx + ny * ly;
                                    boolean sunSide = sunInto > 0.02f && night < 0.95f;
                                    float sunOut = 1f / TornadoMath.max(0.12f, sunInto);
                                    color = skin(walls, light, id, skin, along, v / stretch, leaning ? NEVER : eaves / stretch, pixel * (0.6f + 0.4f / TornadoMath.max(0.15f, facing)), (dy * nx - dx * ny) * into, dz * into, sunSide, (ly * nx - lx * ny) * sunOut, lz * sunOut);
                                    sunny = light.get(3 * id);
                                    open = light.get(3 * id + 1);
                                    int turned = (int) light.get(3 * id + 2);
                                    float side = ((turned >> 8) - 128) / 127f;
                                    leanX = -ny * side;
                                    leanY = nx * side;
                                    leanZ = ((turned & 255) - 128) / 127f;
                                }
                                float tone = blank ? 1f : 0.64f * (0.84f + 0.3f * plot) * (then && plan > 0 ? 0.85f : 1f);
                                if (simple) { // rows of stone or lead
                                    float row = TornadoMath.floor(v / 0.34f);
                                    float seam = 1f - band(part(v / 0.34f), 0.04f, 0.96f, 0.06f) * band(part(u / 0.8f + 0.5f * part(row * 0.5f)), 0.015f, 0.985f, 0.025f);
                                    tone *= 1f - (1f - smooth(0.03f, 0.14f, pixel)) * (0.35f * seam - 0.16f * (hash((int) TornadoMath.floor(u / 0.8f + 0.5f * part(row * 0.5f)) + 700, (int) row + 700) - 0.5f));
                                }
                                tone *= 1f + (1f - smooth(0.006f, 0.03f, pixel)) * 0.35f * (noise(u * 47f + 5000f, v * 47f) - 0.5f); // stone and brick are rough
                                lr = open(color, 16) * tone;
                                lg = open(color, 8) * tone;
                                lb = open(color, 0) * tone;
                                if (simple && before > 0) { // lift houses and low steps on a roof are often covered with lead or slate
                                    lr = mix(lr, 0.13f, 0.6f);
                                    lg = mix(lg, 0.13f, 0.6f);
                                    lb = mix(lb, 0.135f, 0.6f);
                                }
                                float pane = blank || simple ? 0f : ((color >> 24) & 255) / 255f;
                                mirror = pane * real * (0.06f + 0.7f * TornadoMath.pow(1f - facing, 3f)) * (1f - smooth(0.4f, 1.6f, pixel));
                                shine = pane * lit(walls, skin, along, v / stretch, plot) * night * 0.9f * lights;
                            } else {
                                // which side of the roof it is
                                float rx = cx - forms.get(r0 + 3);
                                float ry = cy - forms.get(r0 + 4);
                                int side = 0;
                                int many = planes(forms, r0);
                                for (int k = 1; k < many; k++) {
                                    side = plane(forms, r0, k, rx, ry, 1f) < plane(forms, r0, side, rx, ry, 1f) ? k : side;
                                }
                                nx = -is * plane(forms, r0, side, 1f, 0f, 0f);
                                ny = is * plane(forms, r0, side, 0f, 1f, 0f);
                                one = 1f / TornadoMath.sqrt(1f + nx * nx + ny * ny);
                                nx *= one;
                                ny *= one;
                                nz = one;
                                float tone = 0.75f + 0.5f * plot;
                                float slate = then ? 0.115f : (look == 3 || look == 4 || look == 7 ? 0.22f : 0.12f);
                                if (nz > 0.96f) { // flat: gravel and felt
                                    tone *= 0.8f + 0.4f * noise(x * 0.6f + 3000f, y * 0.6f + 3000f) + 0.25f * (1f - smooth(0.03f, 0.15f, pixel)) * (noise(x * 9f + 3000f, y * 9f + 3000f) - 0.5f);
                                    float stone = then ? 0f : clamp((0.25f - brim(view, shapes, forms, t0, layer, roof, cx, cy)) / TornadoMath.max(0.02f, pixel) + 0.5f) * (1f - smooth(0.25f, 0.8f, pixel));
                                    tone = mix(tone, 0.26f / slate, stone);
                                } else { // slates in rows
                                    float row = z / 0.16f;
                                    float close = 1f - smooth(0.03f, 0.12f, pixel);
                                    int one2 = (int) ((x * ny - y * nx) / TornadoMath.sqrt(nx * nx + ny * ny + 0.0001f) / 0.3f + 9000f + 0.5f * part(TornadoMath.floor(row) * 0.5f));
                                    tone *= 1f + close * (0.5f * (hash(one2, (int) row + 500) - 0.5f) - 0.35f * (1f - smooth(0.05f, 0.25f, part(row))));
                                    tone *= 0.85f + 0.3f * noise(x * 0.4f + 3000f, y * 0.4f + 3000f);
                                }
                                lr = slate * tone;
                                lg = slate * tone * 0.98f;
                                lb = slate * tone * (then ? 1.08f : 0.98f);
                            }
                            if (then && built < 1f) { // the paper of the map, a little browner
                                float ink = mix(white, 1f, wallish * 0.8f);
                                r = mix(mix(0.035f, 0.80f, ink) * 0.86f, lr, built);
                                g = mix(mix(0.026f, 0.72f, ink) * 0.68f, lg, built);
                                b = mix(mix(0.020f, 0.55f, ink) * 0.52f, lb, built);
                            } else {
                                r = lr;
                                g = lg;
                                b = lb;
                            }
                            if (kind == DATED) { // brick red
                                float red = view.get(31) * (1f - 0.92f * built);
                                r = mix(r, mix(0.60f, 0.52f, wallish), red);
                                g = mix(g, mix(0.155f, 0.115f, wallish), red);
                                b = mix(b, mix(0.085f, 0.060f, wallish), red);
                            }
                        }
                    } else {
                        float cx = (x + FAR * CELL / 2f) / CELL;
                        float cy = (FAR * CELL / 2f - y) / CELL;
                        float e = 1f;
                        nx = (land(far, cx - e, cy, day) - land(far, cx + e, cy, day)) / (2f * CELL * e);
                        ny = (land(far, cx, cy + e, day) - land(far, cx, cy - e, day)) / (2f * CELL * e);
                        nz = 1f;
                        float inX = cx + 0.02f * dx; // a little further, one is in the house
                        float inY = cy - 0.02f * dy;
                        boolean house = day > 0f && block(far, inX, inY) > 0f;
                        if (house) {
                            nx = 0f;
                            ny = 0f;
                            if (z < height(far, 0, FAR, cx, cy) + block(far, inX, inY) * day - 0.4f) { // a wall: the side of the cell where the ray came in
                                float sideX = dx > 0f ? part(inX) : 1f - part(inX);
                                float sideY = dy < 0f ? part(inY) : 1f - part(inY);
                                boolean east = sideX * TornadoMath.abs(dy) < sideY * TornadoMath.abs(dx);
                                nx = east ? (dx > 0f ? -1f : 1f) : 0f;
                                ny = east ? 0f : (dy > 0f ? -1f : 1f);
                                nz = 0f;
                            }
                        }
                        one = 1f / TornadoMath.sqrt(nz * nz + nx * nx + ny * ny);
                        nx *= one;
                        ny *= one;
                        nz *= one;
                        white = mix(1f, maps(view, t0, farPhoto, FAR, 0, cx, cy), 0.3f);
                        float paper = mix(1f, 0.3f, built);
                        r = mix(mix(0.035f, 0.80f, white) * paper, calm(photo(farPhoto, FAR * FAR, FAR, cx, cy, 16)) + 0.072f, day);
                        g = mix(mix(0.026f, 0.72f, white) * paper, calm(photo(farPhoto, FAR * FAR, FAR, cx, cy, 8)) + 0.076f, day);
                        b = mix(mix(0.020f, 0.55f, white) * paper, calm(photo(farPhoto, FAR * FAR, FAR, cx, cy, 0)) + 0.060f, day);
                        shine = night * day * (hash((int) (cx * 3f), (int) (cy * 3f)) > 0.93f ? 0.35f : 0.01f);
                    }
                    float sun = TornadoMath.max(0f, nx * lx + ny * ly + nz * lz);
                    if (sun > 0f) {
                        sun = sunny * TornadoMath.max(0f, sun + leanX * lx + leanY * ly + leanZ * lz) / TornadoMath.sqrt(1f + leanX * leanX + leanY * leanY + leanZ * leanZ);
                    }
                    if (near > 0 && sun > 0f && night < 0.95f) {
                        float lift = 0.08f + 0.0008f * (way + t);
                        if (march(view, k0, high, ground, things, shapes, forms, photo, light, id, t0, x + nx * lift, y + ny * lift, z + nz * lift + 0.02f, lx, ly, lz, 0.05f, 900f) > 0f) {
                            sun = 0f;
                        }
                    }
                    // close to walls less of the sky is seen
                    float dim = 1f;
                    if (near == 1 && kind != TREE) {
                        float away = kind == GROUND && k0 >= 0 ? 7f : kind == GROUND ? TornadoMath.max(0f, gap(view, photo, t0, x + HALF, HALF - y)) : (wallish > 0f ? 2.5f + 0.8f * (z - floor) : 8f);
                        dim = 0.55f + 0.45f * clamp(away / 7f);
                    }
                    float gloom = mix(1f, 0.85f, smokeOf(built, now)); // little sun comes through the smoke
                    sun *= 1.35f * gloom * (1f - night);
                    float sky = (0.6f + 0.4f * nz) * dim * (nx * nx + ny * ny + nz * nz < 0.1f ? 1.5f : 1f);
                    sky *= open * (1f + 0.35f * leanZ);
                    float clear = mix(mix(9000f, 12000f, day), mix(2600f, 9000f, day), built);
                    float haze = 1f - TornadoMath.exp(-(way + t) / clear);
                    float found = bounce == 0 && near > 0 ? real * (1f - smooth(250f, 500f, t)) : 0f; // the light of the sky is looked for there, and comes later
                    if (found > 0f) {
                        float gives = found * (1f - haze) * (1f - mirror) * open * (1f + 0.35f * leanZ) * mix(1f, 0.30f, night);
                        matteR = r * gives * mix(1f, 0.75f, night);
                        matteG = g * gives * mix(1f, 0.90f, night);
                        matteB = b * gives * mix(1f, 1.35f, night);
                        sky *= 1f - found;
                        float long1 = 1f / TornadoMath.sqrt(TornadoMath.max(1e-6f, nx * nx + ny * ny + nz * nz));
                        faces = pack(nx * long1, ny * long1, nz * long1);
                    }
                    r *= mix(0.40f * sky + 0.80f * sun, 0.36f * sky + 1.45f * sun, real);
                    g *= mix(0.39f * sky + 0.78f * sun, 0.41f * sky + 1.33f * sun, real);
                    b *= mix(0.41f * sky + 0.72f * sun, 0.52f * sky + 1.12f * sun, real);
                    float lamp = lights * night * real * 1.1f * TornadoMath.exp(-TornadoMath.max(0f, z - floor) / 7f) * (near > 0 ? 1f : 0f);
                    float dusk = mix(1f, 0.30f, night);
                    r = r * dusk * mix(1f, 0.75f, night) + r * lamp * 1.0f + shine;
                    g = g * dusk * mix(1f, 0.90f, night) + g * lamp * 0.62f + shine * 0.62f;
                    b = b * dusk * mix(1f, 1.35f, night) + b * lamp * 0.30f + shine * 0.27f;
                    r = mix(r, hazeR, haze);
                    g = mix(g, hazeG, haze);
                    b = mix(b, hazeB, haze);
                    if (bounce == 0) {
                        first = 1f / (t * ahead);
                    }
                }
                float keep = share * (1f - mirror);
                allR += keep * r;
                allG += keep * g;
                allB += keep * b;
                share *= mirror;
                if (share > 0.015f) {
                    float back = 2f * (dx * nx + dy * ny + dz * nz);
                    ox += t * dx + nx * 0.06f;
                    oy += t * dy + ny * 0.06f;
                    oz += t * dz + nz * 0.06f;
                    dx -= back * nx;
                    dy -= back * ny;
                    dz -= back * nz;
                    way += t;
                }
            }

            float painted = view.get(17);
            if (painted > 0f) {
                float ax = view.get(18);
                float ay = view.get(19);
                dx = view.get(9) + sx * view.get(3) + sy * view.get(6);
                dy = view.get(10) + sx * view.get(4) + sy * view.get(7);
                dz = view.get(11) + sx * view.get(5) + sy * view.get(8);
                float toward = dx * ax + dy * ay;
                if (toward > 0.01f) {
                    float u = SHEET_W / 2f + view.get(20) * (dx * ay - dy * ax) / toward;
                    float v = view.get(21) - view.get(20) * dz / toward;
                    if (u > 0f && v > 0f && u < SHEET_W && v < SHEET_H) {
                        float pr = shade(sheet, 0, SHEET_W, SHEET_H, u, v, 16);
                        float pg = shade(sheet, 0, SHEET_W, SHEET_H, u, v, 8);
                        float pb = shade(sheet, 0, SHEET_W, SHEET_H, u, v, 0);
                        matteR *= 1f - painted;
                        matteG *= 1f - painted;
                        matteB *= 1f - painted;
                        allR = mix(allR, pr * pr, painted);
                        allG = mix(allG, pg * pg, painted);
                        allB = mix(allB, pb * pb, painted);
                    }
                }
            }
            if (lens > 0) {
                float edge = band(rim, -2f, 2f, 1.5f);
                allR = mix(allR, 1f, edge);
                allG = mix(allG, 0.95f, edge);
                allB = mix(allB, 0.85f, edge);
                matteR *= 1f - edge;
                matteG *= 1f - edge;
                matteB *= 1f - edge;
                first = edge > 0f ? -1f : first;
            }
            light.set(3 * id, allR);
            light.set(3 * id + 1, allG);
            light.set(3 * id + 2, allB);
            depth.set(id, first);
            matte.set(4 * id, matteR);
            matte.set(4 * id + 1, matteG);
            matte.set(4 * id + 2, matteB);
            matte.set(4 * id + 3, faces);
        }
    }

    /** A direction in one number, never 0. */
    static float pack(float x, float y, float z) {
        return (int) (127.5f + 127f * x) * 65536f + (int) (127.5f + 127f * y) * 256f + (int) (127.5f + 127f * z);
    }

    static float unpack(float all, int shift) {
        return ((((int) all) >> shift & 255) - 127f) / 127f;
    }

    /** The color of a wall in the middle, as light. @param c 0 red, 1 green, 2 blue */
    static float middle(IntArray walls, int k, int c) {
        return walls.get(k * FACTS + MIDDLE + c) / 65536f;
    }

    /** From where half of the numbers of the light are. @param last those of the last picture */
    static int half(FloatArray view, boolean last) {
        return NOTES + ((((int) view.get(FRAME)) & 1) == (last ? 1 : 0) ? 0 : GLOW * SQUARES);
    }

    /** Looks from each place in one direction, for the light that comes from there: from the sky, or from a house or the street that has the sun or not. Many pictures together know the light from everywhere, so what the last ones found is taken over to where the place is now. */
    static void gather(KernelContext ctx, FloatArray view, FloatArray high, FloatArray ground, IntArray things, IntArray shapes, FloatArray forms, IntArray photo, IntArray walls, FloatArray depth, FloatArray matte, FloatArray glow) {
        int turn = ctx.globalIdx;
        int all = (int) view.get(WIDE);
        int wide = all / 2;
        int tall = (int) view.get(TALL) / 2;
        int square = turn / 16; // rays beside each other are drawn together, as in draw
        int id = (square / (wide / 4) * 4 + turn % 16 / 4) * wide + square % (wide / 4) * 4 + turn % 4;
        if (turn < wide * tall) {
            int frame = (int) view.get(FRAME);
            int px = id % wide * 2 + (frame & 1);
            int py = id / wide * 2 + ((frame >> 1) & 1);
            int full = py * all + px;
            float near = depth.get(full);
            float faces = matte.get(4 * full + 3);
            int to = half(view, false) + GLOW * id;
            float r = 0f;
            float g = 0f;
            float b = 0f;
            float many = 0f;
            boolean turnOf = ((id % wide + id / wide + frame) & 1) == 0; // half of the places look, the others only remember
            if (near > 0f && faces > 0f) {
                float focal = view.get(12);
                float sx = (px + 0.5f + view.get(14) - all / 2f) / focal;
                float sy = (view.get(TALL) / 2f + view.get(13) - py - 0.5f - view.get(15)) / (focal * view.get(STRETCH));
                float x = view.get(0) + (view.get(9) + sx * view.get(3) + sy * view.get(6)) / near;
                float y = view.get(1) + (view.get(10) + sx * view.get(4) + sy * view.get(7)) / near;
                float z = view.get(2) + (view.get(11) + sx * view.get(5) + sy * view.get(8)) / near;
                float nx = unpack(faces, 16);
                float ny = unpack(faces, 8);
                float nz = unpack(faces, 0);
                int lens = (int) view.get(WINDOW);
                float rim = 1f;
                if (lens == 1) {
                    rim = view.get(27) - px;
                } else if (lens == 2) {
                    rim = TornadoMath.sqrt((px - view.get(27)) * (px - view.get(27)) + (py - view.get(28)) * (py - view.get(28))) - view.get(29);
                }
                int t0 = lens > 0 && rim < 0f ? OTHER : TIME;
                float day = view.get(t0 + DAY);
                float night = view.get(25);
                int k = -1;
                if (TornadoMath.abs(x) > HALF - 2f || TornadoMath.abs(y) > HALF - 2f) {
                    for (int i = 0; i < 3; i++) {
                        k = TornadoMath.abs(x - placeX(i)) < AROUND / 2f && TornadoMath.abs(y - placeY(i)) < AROUND / 2f ? i : k;
                    }
                }

                float keepR = 0f;
                float keepG = 0f;
                float keepB = 0f;
                // where this place was in the last picture
                if (view.get(KEEP) > 0f) {
                    float ax0 = view.get(0) + (view.get(9) + sx * view.get(3) + sy * view.get(6)) / near - view.get(BEFORE);
                    float ay0 = view.get(1) + (view.get(10) + sx * view.get(4) + sy * view.get(7)) / near - view.get(BEFORE + 1);
                    float az0 = view.get(2) + (view.get(11) + sx * view.get(5) + sy * view.get(8)) / near - view.get(BEFORE + 2);
                    float ahead = ax0 * view.get(BEFORE + 9) + ay0 * view.get(BEFORE + 10) + az0 * view.get(BEFORE + 11);
                    if (ahead > 0.05f) {
                        int lastWide = (int) view.get(BEFORE + 14) / 2;
                        int lastTall = (int) view.get(BEFORE + 15) / 2;
                        float was = view.get(BEFORE + 12);
                        float qx = 0.5f * (view.get(BEFORE + 14) / 2f + was * (ax0 * view.get(BEFORE + 3) + ay0 * view.get(BEFORE + 4) + az0 * view.get(BEFORE + 5)) / ahead) - 0.5f;
                        float qy = 0.5f * (view.get(BEFORE + 15) / 2f + view.get(BEFORE + 13) - was * view.get(BEFORE + 16) * (ax0 * view.get(BEFORE + 6) + ay0 * view.get(BEFORE + 7) + az0 * view.get(BEFORE + 8)) / ahead) - 0.5f;
                        int ix = (int) TornadoMath.floor(qx);
                        int iy = (int) TornadoMath.floor(qy);
                        int from = half(view, true);
                        float sum = 0f;
                        float oldR = 0f;
                        float oldG = 0f;
                        float oldB = 0f;
                        float oldMany = 0f;
                        for (int i = 0; i < 4; i++) {
                            int ax = ix + (i & 1);
                            int ay = iy + (i >> 1);
                            if (ax >= 0 && ay >= 0 && ax < lastWide && ay < lastTall) {
                                int at = from + GLOW * (ay * lastWide + ax);
                                float same = (1f - TornadoMath.abs(qx - ax)) * (1f - TornadoMath.abs(qy - ay)) + 0.002f;
                                float other = glow.get(at + 5);
                                float turned = other > 0f ? unpack(other, 16) * nx + unpack(other, 8) * ny + unpack(other, 0) * nz : 0f;
                                if (glow.get(at + 3) > 0f && turned > 0.8f && TornadoMath.abs(glow.get(at + 4) * ahead - 1f) < 0.10f) {
                                    sum += same;
                                    oldR += same * glow.get(at);
                                    oldG += same * glow.get(at + 1);
                                    oldB += same * glow.get(at + 2);
                                    oldMany += same * glow.get(at + 3);
                                }
                            }
                        }
                        if (sum > 0.01f) {
                            many = oldMany / sum;
                            keepR = oldR / sum;
                            keepG = oldG / sum;
                            keepB = oldB / sum;
                        }
                    }
                }
                if (turnOf || many < 4f) {
                    // a direction, more often straight ahead of the surface than along it
                    float turnA = 6.2832f * part(hash(px + 331 * (frame & 63), py + 17) + 0.618034f * frame);
                    float up = 1.98f * part(hash(px + 7919, py + 293 * (frame & 63)) + 0.754878f * frame) - 0.99f;
                    float round = TornadoMath.sqrt(1f - up * up);
                    float dx = nx + round * TornadoMath.cos(turnA);
                    float dy = ny + round * TornadoMath.sin(turnA);
                    float dz = nz + up;
                    float one = 1f / TornadoMath.sqrt(TornadoMath.max(1e-6f, dx * dx + dy * dy + dz * dz));
                    dx *= one;
                    dy *= one;
                    dz *= one;
                    float lift = 0.10f + 0.001f / near;
                    float t = march(view, k, high, ground, things, shapes, forms, photo, glow, id, t0, x + nx * lift, y + ny * lift, z + nz * lift, dx, dy, dz, 0.03f, 80f);
                    float smoke = 1f - day;
                    float skyR = mix(0.44f, 0.40f, smoke);
                    float skyG = mix(0.50f, 0.40f, smoke);
                    float skyB = mix(0.64f, 0.42f, smoke);
                    if (t <= 0f) { // brighter around the sun and above the houses
                        float toward = TornadoMath.max(0f, dx * view.get(22) + dy * view.get(23) + dz * view.get(24));
                        float bright = dz < -0.02f ? 0.45f : 1.15f + 0.5f * toward * toward * toward;
                        r = skyR * bright;
                        g = skyG * bright;
                        b = skyB * bright;
                    } else {
                        int met = (int) glow.get(3 * id);
                        int wall = (int) glow.get(3 * id + 1);
                        x += nx * lift + t * dx;
                        y += ny * lift + t * dy;
                        z += nz * lift + t * dz;
                        float hx = 0f;
                        float hy = 0f;
                        float hz = 1f;
                        float cr = 0.20f;
                        float cg = 0.19f;
                        float cb = 0.17f;
                        if (met == -2) {
                            cr = 0.10f;
                            cg = 0.13f;
                            cb = 0.05f;
                        } else if (met >= 0 && wall < 0) {
                            cr = 0.13f;
                            cg = 0.13f;
                            cb = 0.13f;
                        } else if (met >= 0) {
                            int layer = met % SETS;
                            int r0 = met / SETS * ROOF;
                            float plot = (((int) forms.get(r0 + 10)) & 63) / 64f;
                            int skin = layer > 2 && layer < LAYERS ? oldWall(layer - 3, forms.get(r0 + 8), plot) : TornadoMath.max(0, (int) forms.get(r0 + 9) - 1);
                            cr = 0.62f * middle(walls, skin, 0);
                            cg = 0.62f * middle(walls, skin, 1);
                            cb = 0.62f * middle(walls, skin, 2);
                            int w = shapes.get(2) + wall * WALL;
                            float bx = forms.get(w + 2) - forms.get(w);
                            float by = forms.get(w + 3) - forms.get(w + 1);
                            one = 1f / TornadoMath.sqrt(TornadoMath.max(1e-6f, bx * bx + by * by));
                            hx = -by * one;
                            hy = -bx * one;
                            hz = 0f;
                            if (hx * dx + hy * dy > 0f) {
                                hx = -hx;
                                hy = -hy;
                            }
                        }
                        float sun = TornadoMath.max(0f, hx * view.get(22) + hy * view.get(23) + hz * view.get(24)) * (1f - night);
                        if (sun > 0.01f && march(view, k, high, ground, things, shapes, forms, photo, glow, id, t0, x + hx * 0.12f, y + hy * 0.12f, z + hz * 0.12f + 0.02f, view.get(22), view.get(23), view.get(24), 0.05f, 200f) > 0f) {
                            sun = 0f;
                        }
                        sun *= mix(1.15f, 1.35f, day);
                        r = cr * (0.75f * skyR + 1.45f * sun); // what comes there after more than one house is a guess
                        g = cg * (0.75f * skyG + 1.33f * sun);
                        b = cb * (0.75f * skyB + 1.12f * sun);
                    }
                    many = TornadoMath.min(view.get(KEEP), many) + 1f;
                    float part = 1f / many;
                    r = mix(keepR, r, part);
                    g = mix(keepG, g, part);
                    b = mix(keepB, b, part);
                } else {
                    r = keepR;
                    g = keepG;
                    b = keepB;
                }
            }
            glow.set(to, r);
            glow.set(to + 1, g);
            glow.set(to + 2, b);
            glow.set(to + 3, many);
            glow.set(to + 4, near);
            glow.set(to + 5, faces);
        }
    }

    /** Takes the mean with places beside that lie on the same surface, so that the light is calm. @param from where to read: 0 from the glow, 1 from soft @param step pixels to the next place */
    static void soften(KernelContext ctx, FloatArray view, FloatArray glow, FloatArray soft, int from, int step) {
        int id = ctx.globalIdx;
        int wide = (int) view.get(WIDE) / 2;
        int tall = (int) view.get(TALL) / 2;
        if (id < wide * tall) {
            int guide = half(view, false);
            float near = glow.get(guide + GLOW * id + 4);
            float faces = glow.get(guide + GLOW * id + 5);
            int half = 3 * SQUARES;
            int to = (from == 0 ? 0 : from == 1 ? half : 0) + 3 * id;
            float r = 0f;
            float g = 0f;
            float b = 0f;
            float sum = 0f;
            if (faces > 0f) {
                float nx = unpack(faces, 16);
                float ny = unpack(faces, 8);
                float nz = unpack(faces, 0);
                int x = id % wide;
                int y = id / wide;
                // how much one over the distance changes from pixel to pixel on this surface: on a plane, always the same
                float ax = slope(glow, guide, id, 1, x > 0, x < wide - 1, near);
                float ay = slope(glow, guide, id, wide, y > 0, y < tall - 1, near);
                for (int j = -2; j <= 2; j++) {
                    for (int i = -2; i <= 2; i++) {
                        int cx = x + i * step;
                        int cy = y + j * step;
                        if (cx >= 0 && cy >= 0 && cx < wide && cy < tall) {
                            int at = cy * wide + cx;
                            float other = glow.get(guide + GLOW * at + 5);
                            if (other > 0f && unpack(other, 16) * nx + unpack(other, 8) * ny + unpack(other, 0) * nz > 0.9f) {
                                float off = TornadoMath.abs(glow.get(guide + GLOW * at + 4) - near - i * step * ax - j * step * ay) / near;
                                float w = TornadoMath.exp(-0.35f * (i * i + j * j) - off * 45f);
                                int read = from == 0 ? guide + GLOW * at : (from == 1 ? 0 : half) + 3 * at;
                                r += w * (from == 0 ? glow.get(read) : soft.get(read));
                                g += w * (from == 0 ? glow.get(read + 1) : soft.get(read + 1));
                                b += w * (from == 0 ? glow.get(read + 2) : soft.get(read + 2));
                                sum += w;
                            }
                        }
                    }
                }
                sum = TornadoMath.max(sum, 1e-6f);
            }
            soft.set(to, sum > 0f ? r / sum : 0f);
            soft.set(to + 1, sum > 0f ? g / sum : 0f);
            soft.set(to + 2, sum > 0f ? b / sum : 0f);
        }
    }

    /** The smaller one of the steps to both sides, because the other one may go over an edge. */
    static float slope(FloatArray glow, int guide, int id, int beside, boolean before, boolean after, float near) {
        float a = before ? near - glow.get(guide + GLOW * (id - beside) + 4) : 1e9f;
        float b = after ? glow.get(guide + GLOW * (id + beside) + 4) - near : 1e9f;
        return TornadoMath.abs(a) < TornadoMath.abs(b) ? a : b;
    }

    /** Gives each pixel the light of the squares around it that lie on the same surface. */
    static void shine(KernelContext ctx, FloatArray view, FloatArray light, FloatArray depth, FloatArray matte, FloatArray glow, FloatArray soft) {
        int id = ctx.globalIdx;
        int all = (int) view.get(WIDE);
        int wide = all / 2;
        int tall = (int) view.get(TALL) / 2;
        if (id < all * (int) view.get(TALL)) {
            float faces = matte.get(4 * id + 3);
            if (faces > 0f && depth.get(id) > 0f) {
                float near = depth.get(id);
                int guide = half(view, false);
                int frame = (int) view.get(FRAME);
                float qx = (id % all - (frame & 1)) / 2f;
                float qy = (id / all - ((frame >> 1) & 1)) / 2f;
                int ix = (int) TornadoMath.floor(qx);
                int iy = (int) TornadoMath.floor(qy);
                float nx = unpack(faces, 16);
                float ny = unpack(faces, 8);
                float nz = unpack(faces, 0);
                float r = 0f;
                float g = 0f;
                float b = 0f;
                float sum = 0f;
                for (int i = 0; i < 4; i++) {
                    int ax = TornadoMath.max(0, TornadoMath.min(wide - 1, ix + (i & 1)));
                    int ay = TornadoMath.max(0, TornadoMath.min(tall - 1, iy + (i >> 1)));
                    int at = ay * wide + ax;
                    float other = glow.get(guide + GLOW * at + 5);
                    if (other > 0f) {
                        float turned = TornadoMath.max(0f, unpack(other, 16) * nx + unpack(other, 8) * ny + unpack(other, 0) * nz);
                        float w = (0.05f + (1f - clamp(TornadoMath.abs(qx - ax))) * (1f - clamp(TornadoMath.abs(qy - ay)))) * TornadoMath.exp(-20f * TornadoMath.abs(glow.get(guide + GLOW * at + 4) / near - 1f)) * (0.002f + turned * turned * turned * turned);
                        r += w * soft.get(3 * at);
                        g += w * soft.get(3 * at + 1);
                        b += w * soft.get(3 * at + 2);
                        sum += w;
                    }
                }
                if (sum <= 1e-7f) { // nothing beside it lies on the same surface
                    r = 0.25f;
                    g = 0.27f;
                    b = 0.31f;
                    sum = 1f;
                }
                light.set(3 * id, light.get(3 * id) + matte.get(4 * id) * r / sum);
                light.set(3 * id + 1, light.get(3 * id + 1) + matte.get(4 * id + 1) * g / sum);
                light.set(3 * id + 2, light.get(3 * id + 2) + matte.get(4 * id + 2) * b / sum);
            }
        }
    }

    static float smokeOf(float built, float now) {
        return built * (1f - now);
    }

    /** Draws the edges in ink, adds up the pictures while nothing moves, and makes them ready for the page. */
    static float bright(FloatArray light, int id) {
        return TornadoMath.sqrt(clamp(0.3f * light.get(3 * id) + 0.6f * light.get(3 * id + 1) + 0.1f * light.get(3 * id + 2)));
    }

    /** Straight edges would look like stairs while the camera moves. This finds how far a step of such a stair goes, after FXAA by Timothy Lottes. @return how much of the pixel beside it to take: for the one to the right, less than 0 for the left, and for the ones below and above plus or minus one more */
    static float stair(FloatArray light, int id, int wide, int tall) {
        float m = bright(light, id);
        float n = bright(light, id - wide);
        float s = bright(light, id + wide);
        float w = bright(light, id - 1);
        float e = bright(light, id + 1);
        float most = TornadoMath.max(m, TornadoMath.max(TornadoMath.max(n, s), TornadoMath.max(w, e)));
        float range = most - TornadoMath.min(m, TornadoMath.min(TornadoMath.min(n, s), TornadoMath.min(w, e)));
        float is = 0f;
        if (range > TornadoMath.max(0.04f, 0.12f * most)) {
            float nw = bright(light, id - wide - 1);
            float ne = bright(light, id - wide + 1);
            float sw = bright(light, id + wide - 1);
            float se = bright(light, id + wide + 1);
            boolean flat = 2f * TornadoMath.abs(n + s - 2f * m) + TornadoMath.abs(ne + se - 2f * e) + TornadoMath.abs(nw + sw - 2f * w) >= 2f * TornadoMath.abs(w + e - 2f * m) + TornadoMath.abs(nw + ne - 2f * n) + TornadoMath.abs(sw + se - 2f * s);
            float one = flat ? n : w;
            float two = flat ? s : e;
            boolean first = TornadoMath.abs(one - m) >= TornadoMath.abs(two - m);
            int across = (flat ? wide : 1) * (first ? -1 : 1);
            int along = flat ? 1 : wide;
            float half = 0.5f * (m + (first ? one : two));
            float enough = 0.25f * TornadoMath.max(TornadoMath.abs(one - m), TornadoMath.abs(two - m));
            int last = wide * tall - wide - 1;
            float ends = 0f;
            float best = 99f;
            float all = 0f;
            for (int way = -1; way <= 1; way += 2) {
                float end = 0f;
                int far = 0;
                for (int i = 1; i <= 12 && TornadoMath.abs(end) < enough; i++) {
                    int at = id + way * i * along;
                    far = i;
                    end = at > wide && at < last ? 0.5f * (bright(light, at) + bright(light, at + across)) - half : 1f;
                }
                all += far;
                if (far < best) {
                    best = far;
                    ends = end;
                }
            }
            float part = (ends < 0f) != (m < half) ? 0.5f - best / all : 0f;
            float soft = clamp(TornadoMath.abs((2f * (n + s + w + e) + nw + ne + sw + se) / 12f - m) / range);
            soft = soft * soft * (3f - 2f * soft);
            part = TornadoMath.max(part, 0.4f * soft * soft);
            is = part > 0.01f ? (part + (flat ? 1f : 0f)) * (first ? -1f : 1f) : 0f;
        }
        return is;
    }

    static float shown(float light, float expose) {
        float v = 1.22f * light * expose;
        float is = v < 0.6f ? v : 0.6f + 0.4f * (1f - TornadoMath.exp(-(v - 0.6f) / 0.4f)); // very bright things keep a little detail
        return TornadoMath.sqrt(clamp(is));
    }

    static void develop(KernelContext ctx, FloatArray view, FloatArray light, FloatArray depth, FloatArray sum, IntArray picture) {
        int id = ctx.globalIdx;
        int wide = (int) view.get(WIDE);
        int tall = (int) view.get(TALL);
        if (id < wide * tall) {
            int x = id % wide;
            int y = id / wide;
            float line = 0f;
            float d = depth.get(id);
            if (x > 0 && y > 0 && x < wide - 1 && y < tall - 1) {
                float a = depth.get(id - 1);
                float b = depth.get(id + 1);
                float c = depth.get(id - wide);
                float e = depth.get(id + wide);
                if (TornadoMath.min(d, TornadoMath.min(TornadoMath.min(a, b), TornadoMath.min(c, e))) >= 0f) {
                    float bend = TornadoMath.max(TornadoMath.abs(a + b - 2f * d), TornadoMath.abs(c + e - 2f * d));
                    line = clamp((bend / TornadoMath.max(d, 1e-5f) - 0.006f) * 90f) * mix(0.60f, 0.22f, view.get(TIME + DAY)) * (1f - view.get(17)) * (1f - 0.85f * view.get(30));
                }
            }
            float many = view.get(16);
            float beside = many < 2f && x > 1 && y > 1 && x < wide - 2 && y < tall - 2 ? stair(light, id, wide, tall) : 0f;
            int other = id + (TornadoMath.abs(beside) >= 1f ? (beside > 0f ? wide : -wide) : (beside > 0f ? 1 : -1));
            beside = TornadoMath.abs(beside) >= 1f ? TornadoMath.abs(beside) - 1f : TornadoMath.abs(beside);
            float edge = 1f - 0.24f * TornadoMath.pow((x - wide / 2f) * (x - wide / 2f) / (wide * wide / 4f) * 0.6f + (y - tall / 2f) * (y - tall / 2f) / (tall * tall / 4f) * 0.4f, 1.5f);
            int color = 0xff000000;
            for (int k = 0; k < 3; k++) {
                float v = TornadoMath.min(4f, light.get(3 * id + k));
                if (beside > 0f) {
                    v = mix(v, TornadoMath.min(4f, light.get(3 * other + k)), beside);
                } else if (x > 0 && y > 0 && x < wide - 1 && y < tall - 1) { // a little sharper
                    float mean = 0.25f * (light.get(3 * id - 3 + k) + light.get(3 * id + 3 + k) + light.get(3 * (id - wide) + k) + light.get(3 * (id + wide) + k));
                    v = TornadoMath.max(0f, v + TornadoMath.max(-0.12f * v, TornadoMath.min(0.12f * v, 0.3f * (v - mean))));
                }
                v = v * (1f - line);
                float before = many > 0f ? sum.get(3 * id + k) : 0f;
                v = (before * many + v) / (many + 1f);
                sum.set(3 * id + k, v);
            }
            float first = shown(sum.get(3 * id) * edge, view.get(EXPOSE));
            float second = shown(sum.get(3 * id + 1) * edge, view.get(EXPOSE));
            float third = shown(sum.get(3 * id + 2) * edge, view.get(EXPOSE));
            float gray = 0.25f * first + 0.5f * second + 0.25f * third;
            float most = TornadoMath.max(first, TornadoMath.max(second, third));
            float full = (most - TornadoMath.min(first, TornadoMath.min(second, third))) / TornadoMath.max(0.02f, most);
            float more = 1f + VIVID * TornadoMath.max(-0.25f, 1f - 1.35f * full); // pale colors gain most, strong ones do not get garish
            for (int k = 0; k < 3; k++) {
                float v = clamp(gray + ((k == 0 ? first : (k == 1 ? second : third)) - gray) * more);
                v = mix(v, v * v * (3f - 2f * v), 0.22f); // a little more contrast
                color |= (int) (255f * v + 0.5f) << (8 * k);
            }
            picture.set(id, color);
        }
    }
}
