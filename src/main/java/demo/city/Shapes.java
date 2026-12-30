package demo.city;

import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import uk.ac.manchester.tornado.api.types.arrays.FloatArray;
import uk.ac.manchester.tornado.api.types.arrays.IntArray;

/** The exact walls and roofs of all houses. tools/shapes.py made them; what the numbers are stands in City. @param tallest the highest place of each layer, above the sea */
record Shapes(IntArray cells, FloatArray forms, float[] tallest) {

    private static final double MARGIN = 0.25; // a cell knows walls that are so close

    static Shapes read() {
        try (var in = Download.get("shapes.gz")) {
            var head = numbers(in, 1 + City.SETS);
            int roofs = head.getInt(), walls = 0;
            var many = new int[City.SETS];
            for (int k = 0; k < many.length; k++) {
                many[k] = head.getInt();
                walls += many[k];
            }
            var middles = new int[City.SETS * City.CELLS];
            for (int k = 0; k < City.SETS; k++) {
                var one = numbers(in, City.CELLS);
                for (int i = 0, is = 0; i < City.CELLS; i++) {
                    middles[k * City.CELLS + i] = is += one.getInt();
                }
            }
            var numbers = numbers(in, roofs * City.ROOF + walls * City.WALL);
            var forms = new FloatArray(roofs * City.ROOF + walls * City.WALL);
            for (int i = 0; i < forms.getSize(); i++) {
                forms.set(i, numbers.getFloat());
            }
            var sides = numbers(in, 2 * walls);
            float[] tallest = tallest(many, forms, sides);
            return new Shapes(cells(middles, many, forms, roofs * City.ROOF, sides), forms, tallest);
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    private static ByteBuffer numbers(InputStream in, int many) throws IOException {
        return ByteBuffer.wrap(in.readNBytes(4 * many)).order(ByteOrder.LITTLE_ENDIAN);
    }

    private static float[] tallest(int[] many, FloatArray forms, ByteBuffer sides) {
        var all = new float[many.length];
        for (int layer = 0, at = 0; layer < many.length; layer++) {
            for (int end = at + 8 * many[layer]; at < end; at += 4) {
                int roof = sides.getInt(at) * City.ROOF;
                all[layer] = roof > 0 ? Math.max(all[layer], forms.get(roof + 12) + forms.get(roof + 11)) : all[layer];
            }
        }
        return all;
    }

    /** Finds out which walls pass each cell. */
    private static IntArray cells(int[] middles, int[] many, FloatArray forms, int from, ByteBuffer sides) {
        var passing = new int[middles.length];
        each(many, forms, from, (at, wall) -> passing[at]++);
        int size = 0;
        var next = new int[middles.length];
        for (int i = 0; i < passing.length; i++) {
            next[i] = size;
            size += passing[i] > 0 ? passing[i] + 2 : 0;
        }
        int lists = City.HEAD + middles.length, pairs = lists + size;
        var all = new IntArray(pairs + sides.remaining() / 4);
        all.set(0, lists);
        all.set(1, pairs);
        all.set(2, from);
        for (int i = 0; i < middles.length; i++) {
            all.set(City.HEAD + i, passing[i] > 0 ? -next[i] - 1 : middles[i]);
            if (passing[i] > 0) {
                all.set(lists + next[i]++, middles[i]);
                all.set(lists + next[i]++, passing[i]);
            }
        }
        each(many, forms, from, (at, wall) -> all.set(lists + next[at]++, wall));
        for (int i = pairs; i < all.getSize(); i++) {
            all.set(i, sides.getInt());
        }
        return all;
    }

    private interface Pass {
        void through(int cell, int wall);
    }

    private static void each(int[] many, FloatArray forms, int from, Pass pass) {
        for (int layer = 0, wall = 0; layer < many.length; layer++) {
            for (int end = wall + many[layer]; wall < end; wall++) {
                int w = from + wall * City.WALL;
                double ax = forms.get(w), ay = forms.get(w + 1), bx = forms.get(w + 2), by = forms.get(w + 3), size = Math.max(1e-6, Math.hypot(bx - ax, by - ay));
                double nx = (ay - by) / size, ny = (bx - ax) / size, near = (0.5 + MARGIN) * (Math.abs(nx) + Math.abs(ny));
                for (int y = cell(Math.min(ay, by) - MARGIN); y <= cell(Math.max(ay, by) + MARGIN); y++) {
                    for (int x = cell(Math.min(ax, bx) - MARGIN); x <= cell(Math.max(ax, bx) + MARGIN); x++) {
                        if (Math.abs((x + 0.5 - ax) * nx + (y + 0.5 - ay) * ny) <= near) {
                            pass.through(layer * City.CELLS + y * City.SIDE + x, wall);
                        }
                    }
                }
            }
        }
    }

    private static int cell(double v) {
        return Math.clamp((int) Math.floor(v), 0, City.SIDE - 1);
    }
}
