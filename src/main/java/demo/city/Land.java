package demo.city;

import java.awt.image.BufferedImage;
import java.io.IOException;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import javax.imageio.ImageIO;
import uk.ac.manchester.tornado.api.types.arrays.FloatArray;
import uk.ac.manchester.tornado.api.types.arrays.IntArray;

/** What is known about the city: measured heights, the outlines of the houses, three old maps, a map of today, and a painting. A second picture follows the first in the same array. The folder tools made the files. */
record Land(FloatArray ground, IntArray things, Shapes shapes, IntArray photo, IntArray walls, FloatArray far, IntArray farPhoto, IntArray sheet, List<Dated> dated) {

    /** A building of today whose year is known. @param x, y meters from the middle @param high meters */
    record Dated(int year, String name, int x, int y, int high) {
    }

    /** @return meters from the ground to the roof in the middle of a building, or half its height if there is a yard */
    double roof(Dated d) {
        int x = Math.clamp(d.x + City.SIDE / 2, 0, City.SIDE - 1), y = Math.clamp(City.SIDE / 2 - d.y, 0, City.SIDE - 1);
        double high = (things.get(y * City.SIDE + x) & 1023) / 4.0;
        return high > 3 ? high : d.high / 2.0;
    }

    static Land read() {
        var files = new ArrayList<>(List.of("ground.png", "around_ground.png", "roofs.png", "kinds.png", "times.png", "around_trees.png", "trees.png", "shapes.gz",
                "today.jpg", "map1650.jpg", "map1809.jpg", "map1850.jpg", "map1889.jpg", "map1955.jpg", "edges_old.png", "edges_now.png", "edges_then.png"));
        for (String row : lines("walls/walls.csv")) {
            String name = "walls/" + row.substring(0, row.indexOf(','));
            files.addAll(List.of(name + ".jpg", name + "_night.jpg"));
            if (Land.class.getResource("/data/" + name + "_deep.png") != null) {
                files.add(name + "_deep.png");
            }
        }
        files.addAll(List.of("farground.png", "far.png", "far.jpg", "farmaps.jpg", "around.jpg", "wyld.jpg"));
        Download.start(files);
        return new Land(grounds(), allThings(), Shapes.read(), maps(), painted(), around(), colors("farmaps.jpg", "far.jpg", "around.jpg"), colors("wyld.jpg"), rows());
    }

    private static BufferedImage image(String name) {
        try (var in = Download.get(name)) {
            return ImageIO.read(in);
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    /** All the numbers of one band of a picture. */
    private static int[] band(String name, int band) {
        var raster = image(name).getRaster();
        return raster.getSamples(0, 0, raster.getWidth(), raster.getHeight(), band, (int[]) null);
    }

    /** The ground of the city, and behind it a second square with the three places outside. */
    private static FloatArray grounds() {
        int[] city = band("ground.png", 0), around = band("around_ground.png", 0);
        var all = new FloatArray(2 * City.CELLS);
        for (int i = 0; i < city.length; i++) {
            all.set(i, city[i] / 50f);
        }
        for (int i = 0; i < around.length; i++) {
            all.set(City.CELLS + outside(i), around[i] / 50f);
        }
        return all;
    }

    /** Where a cell of one of the places outside is in their square. */
    private static int outside(int i) {
        int place = i / (City.AROUND * City.AROUND), one = i % (City.AROUND * City.AROUND);
        return (City.ASIDE + one / City.AROUND) * City.SIDE + City.ASIDE + place * City.NEXT + one % City.AROUND;
    }

    /** The land around: bare, then with its trees, then only its houses, as blocks above the bare land. What is not green on the map and high is taken for a house. */
    private static FloatArray around() {
        FloatArray both = heights("farground.png", "far.png");
        int many = City.FAR * City.FAR;
        var all = new FloatArray(3 * many);
        var map = image("far.jpg");
        for (int i = 0; i < many; i++) {
            float bare = both.get(i), high = both.get(many + i) - bare;
            int c = map.getRGB(i % City.FAR, i / City.FAR), r = c >> 16 & 255, g = c >> 8 & 255, b = c & 255;
            boolean house = high > 2.5f && (g < r + 8 || g < b + 8);
            all.set(i, bare);
            all.set(many + i, house ? bare : both.get(many + i));
            all.set(2 * many + i, house ? high : 0);
        }
        return all;
    }

    private static FloatArray heights(String... names) {
        FloatArray all = null;
        int from = 0;
        for (int n = 0; n < names.length; n++) {
            int[] one = band(names[n], 0);
            all = all == null ? new FloatArray(names.length * one.length) : all;
            for (int i = 0; i < one.length; i++) {
                all.set(from + i, one[i] / 50f);
            }
            from += one.length;
        }
        return all;
    }

    /** Red, green, blue: one picture after the other. */
    private static IntArray colors(String... names) {
        IntArray all = null;
        int from = 0;
        for (int n = 0; n < names.length; n++) {
            var image = image(names[n]);
            int w = image.getWidth(), h = image.getHeight();
            all = all == null ? new IntArray(names.length == 3 ? 2 * w * h + 12 * City.AROUND * City.AROUND : names.length * w * h) : all;
            var row = new int[w];
            for (int y = 0; y < h; y++) {
                image.getRGB(0, y, w, 1, row, 0, w);
                for (int x = 0; x < w; x++) {
                    all.set(from + y * w + x, row[x] & 0xffffff);
                }
            }
            from += w * h;
        }
        return all;
    }

    /** First the three old maps, one in each color, then the map of today, then the edges of the houses. */
    private static IntArray maps() {
        int size = City.PHOTO * City.PHOTO;
        var all = new IntArray(5 * size);
        var today = image("today.jpg");
        var row = new int[City.PHOTO];
        for (int y = 0; y < City.PHOTO; y++) {
            today.getRGB(0, y, City.PHOTO, 1, row, 0, City.PHOTO);
            for (int x = 0; x < City.PHOTO; x++) {
                all.set(size + y * City.PHOTO + x, row[x] & 0xffffff);
            }
        }
        int shift = 16;
        for (String name : List.of("map1650.jpg", "map1809.jpg", "map1850.jpg")) {
            into(all, 0, shift, band(name, 0));
            shift -= 8;
        }
        into(all, 0, 24, band("map1889.jpg", 0));
        into(all, size, 24, band("map1955.jpg", 0));
        int from = 2 * size;
        for (String name : List.of("edges_old.png", "edges_now.png", "edges_then.png")) {
            var raster = image(name).getRaster();
            for (int k = 0; k < 4; k++) {
                into(all, from, 8 * k, raster.getSamples(0, 0, City.PHOTO, City.PHOTO, k, (int[]) null));
            }
            from += size;
        }
        return all;
    }

    private static void into(IntArray all, int from, int shift, int[] numbers) {
        for (int i = 0; i < numbers.length; i++) {
            all.set(from + i, all.get(from + i) | numbers[i] << shift);
        }
    }

    /** What is in the numbers stands in City. */
    private static IntArray allThings() {
        int[] high = band("roofs.png", 0), far = band("kinds.png", 0), year = band("kinds.png", 1), house = band("kinds.png", 2), look = band("times.png", 1);
        int[] trees = band("around_trees.png", 0), green = band("trees.png", 0);
        var all = new IntArray(2 * high.length);
        for (int i = 0; i < trees.length; i++) {
            all.set(high.length + outside(i), trees[i]);
        }
        for (int i = 0; i < high.length; i++) {
            all.set(i, ((house[i] & 1) == 0 ? green[i] : high[i]) | far[i] << 10 | year[i] << 18 | (house[i] & 1) << 26 | look[i] << 27);
        }
        return all;
    }

    /** Pictures of walls, each in five sizes, with the light in its windows at night behind the colors. Before them stands how wide the picture is, how high the ground floor, a storey and the crown are, in millimeters, how many storeys there are, and how many windows beside each other. */
    private static IntArray painted() {
        var rows = lines("walls/walls.csv");
        int deep = City.WALLS * City.FACTS + rows.size() * City.wallSize();
        var all = new IntArray(deep + rows.size() * City.DEEP);
        for (int k = 0; k < rows.size(); k++) {
            String[] row = rows.get(k).split(",");
            for (int i = 0; i < 4; i++) {
                all.set(k * City.FACTS + i, (int) Math.round(1000 * Double.parseDouble(row[1 + i])));
            }
            all.set(k * City.FACTS + 4, Integer.parseInt(row[5]));
            all.set(k * City.FACTS + 5, Integer.parseInt(row[6]));
            int w = City.WALL_W, h = City.WALL_H, at = City.WALLS * City.FACTS + k * City.wallSize();
            int[] now = image("walls/" + row[0] + ".jpg").getRGB(0, 0, w, h, null, 0, w), night = band("walls/" + row[0] + "_night.jpg", 0); // half as wide and high
            for (int i = 0; i < now.length; i++) {
                now[i] = now[i] & 0xffffff | night[i / w / 2 * (w / 2) + i % w / 2] << 24;
            }
            for (int level = 0; level < City.LEVELS; level++) {
                for (int i = 0; i < now.length; i++) {
                    all.set(at + i, now[i]);
                }
                at += now.length;
                now = half(now, w, h);
                w /= 2;
                h /= 2;
            }
            middle(all, k);
            all.set(k * City.FACTS + City.DEEP_FROM, deep + k * City.DEEP);
            if (Land.class.getResource("/data/walls/" + row[0] + "_deep.png") != null) {
                all.set(k * City.FACTS + City.HAS_DEEP, row[0].startsWith("glass") || row[0].startsWith("metal") ? 25 : 100); // new fronts are flatter
                deep(all, deep + k * City.DEEP, band("walls/" + row[0] + "_deep.png", 0), Double.parseDouble(row[1]));
            }
        }
        return all;
    }

    /** The color of a wall without its details, as light. */
    private static void middle(IntArray all, int k) {
        int last = City.LEVELS - 1, many = (City.WALL_W >> last) * (City.WALL_H >> last), from = City.WALLS * City.FACTS + (k + 1) * City.wallSize() - many;
        var sum = new double[3];
        for (int i = 0; i < many; i++) {
            for (int c = 0; c < 3; c++) {
                double v = (all.get(from + i) >> 16 - 8 * c & 255) / 255.0;
                sum[c] += v * v / many;
            }
        }
        for (int c = 0; c < 3; c++) {
            all.set(k * City.FACTS + City.MIDDLE + c, (int) (65536 * sum[c]));
        }
    }

    /** What stands in the numbers is told in City. @param out how far each place stands out, 0 to 255 @param meters how wide the wall is */
    private static void deep(IntArray all, int at, int[] out, double meters) {
        int w = City.DEEP_W, h = City.DEEP_H;
        for (int level = 0; level < City.DEEP_LEVELS; level++) {
            double steep = City.DEPTH / 255 * w / meters / 2;
            int[] soft = soft(out, w, h, Math.max(1, (int) Math.round(0.22 * w / meters)));
            for (int y = 0; y < h; y++) {
                for (int x = 0; x < w; x++) {
                    double dx = steep * (out[y * w + Math.max(0, x - 1)] - out[y * w + Math.min(w - 1, x + 1)]), dy = steep * (out[Math.min(h - 1, y + 1) * w + x] - out[Math.max(0, y - 1) * w + x]);
                    double most = Math.max(1, Math.hypot(dx, dy));
                    all.set(at + y * w + x, out[y * w + x] | (int) Math.round(128 + 127 * dx / most) << 8 | (int) Math.round(128 + 127 * dy / most) << 16 | soft[y * w + x] << 24);
                }
            }
            at += w * h;
            var next = new int[w * h / 4];
            for (int i = 0; i < next.length; i++) {
                int a = i / (w / 2) * 2 * w + i % (w / 2) * 2;
                next[i] = (out[a] + out[a + 1] + out[a + w] + out[a + w + 1] + 2) / 4;
            }
            out = next;
            w /= 2;
            h /= 2;
        }
    }

    /** The mean of the places around, up to r to each side. */
    private static int[] soft(int[] from, int w, int h, int r) {
        var across = new int[from.length];
        var to = new int[from.length];
        for (int turn = 0; turn < 2; turn++) {
            int[] read = turn == 0 ? from : across, write = turn == 0 ? across : to;
            int along = turn == 0 ? w : h, rows = turn == 0 ? h : w, step = turn == 0 ? 1 : w, next = turn == 0 ? w : 1;
            for (int j = 0; j < rows; j++) {
                for (int i = 0; i < along; i++) {
                    int sum = 0;
                    for (int d = -r; d <= r; d++) {
                        sum += read[j * next + Math.clamp(i + d, 0, along - 1) * step];
                    }
                    write[j * next + i * step] = sum / (2 * r + 1);
                }
            }
        }
        return to;
    }

    private static int[] half(int[] from, int w, int h) {
        var to = new int[from.length / 4];
        for (int i = 0; i < to.length; i++) {
            int at = i / (w / 2) * 2 * w + i % (w / 2) * 2;
            for (int shift = 0; shift < 32; shift += 8) {
                int sum = (from[at] >>> shift & 255) + (from[at + 1] >>> shift & 255) + (from[at + w] >>> shift & 255) + (from[at + w + 1] >>> shift & 255);
                to[i] |= (sum + 2) / 4 << shift;
            }
        }
        return to;
    }

    private static List<String> lines(String name) {
        try (var in = Land.class.getResourceAsStream("/data/" + name)) {
            return new String(in.readAllBytes(), StandardCharsets.UTF_8).lines().skip(1).toList();
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    static List<Dated> rows() {
        return lines("dated.csv").stream().map(Land::row).toList();
    }

    /** A name can have commas, and then stands in quotes. */
    private static Dated row(String line) {
        int a = line.indexOf(','), c = line.length();
        var last = new int[3];
        for (int k = 2; k >= 0; k--) {
            int before = line.lastIndexOf(',', c - 1);
            last[k] = Integer.parseInt(line.substring(before + 1, c).strip());
            c = before;
        }
        return new Dated(Integer.parseInt(line.substring(0, a)), line.substring(a + 1, c).replace("\"", ""), last[0], last[1], last[2]);
    }
}
