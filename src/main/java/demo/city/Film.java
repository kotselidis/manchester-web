package demo.city;

import java.io.IOException;
import java.io.UncheckedIOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;

/** The story of the city: chapters from story.json, one after the other, and the way of the camera through them. */
final class Film {

    private static final double QUICK = 0.55; // how fast a flight may feel
    private static final double PACE = 7.5; // meters in a second: a ride through the streets goes on average no faster than this
    static final double BEFORE = 0.6, AFTER = 1.2; // seconds around what the narrator says

    /** @param from seconds from the start @param pin a place in meters, with its height, or null @param extra not in the film, only a stop */
    record Chapter(String id, String name, double from, double takes, double[] pin, boolean extra, Scene last) {
    }

    /** A moment of the film. @param way along a ride, or null */
    private record Key(double at, Scene scene, Way way) {

        /** A flight that would be too fast to follow becomes a cut. */
        boolean cuts(Key next) {
            Look a = scene.look(), b = next.scene.look();
            boolean other = a.away() < 10 != b.away() < 10 || a.focal() != b.focal() || a.away() < 10 && (way == null || next.way == null || !way.ride.equals(next.way.ride));
            return other || !(a.away() < 10) && a.distance(b) * 1.9 / (next.at - at) > QUICK;
        }

        /** @return the next key, or a place before it on the same ride if it is too far to get there calmly */
        Key calmly(Key next, Film film) {
            if (!same(this, next)) {
                return next;
            }
            double most = PACE * (next.at - at) / film.rides.get(way.ride).length, go = next.way.part - way.part;
            var there = new Way(way.ride, way.part + Math.clamp(go, -most, most), next.way.turn, next.way.pitch);
            var s = next.scene;
            return new Key(next.at, new Scene(film.ride(there), s.time(), s.paint(), s.night(), s.other(), s.window(), s.x(), s.y()), there);
        }
    }

    private record Way(String ride, double part, double turn, double pitch) {
    }

    private final List<Key> keys = new ArrayList<>();
    private final List<Chapter> chapters = new ArrayList<>();
    private final Map<String, double[][]> rides = new HashMap<>();
    private final double takes;

    Film() {
        json("/data/rides.json").properties().forEach(r -> {
            var points = new double[r.getValue().size()][3];
            for (int i = 0; i < points.length; i++) {
                for (int k = 0; k < 3; k++) {
                    points[i][k] = r.getValue().get(i).get(k).asDouble();
                }
            }
            rides.put(r.getKey(), points);
        });
        double from = 0;
        for (var c : json("/META-INF/resources/story.json")) {
            double takes = BEFORE + c.path("seconds").asDouble(c.get("text").asString().split(" ").length / 2.4) + AFTER;
            boolean extra = c.path("extra").asBoolean(false);
            Key key = null;
            for (var k : c.get("keys")) {
                key = key(from + takes * k.get(0).asDouble(), k.get(1));
                key = extra || keys.isEmpty() ? key : keys.getLast().calmly(key, this);
                if (!extra) {
                    keys.add(key);
                }
            }
            var pin = c.get("pin");
            chapters.add(new Chapter(c.get("id").asString(), c.get("name").asString(), from, takes, pin == null ? null : new double[] {pin.get(0).asDouble(), pin.get(1).asDouble(), pin.get(2).asDouble()}, extra, key.scene));
            from += extra ? 0 : takes;
        }
        takes = from;
    }

    private static JsonNode json(String name) {
        try (var in = Film.class.getResourceAsStream(name)) {
            return new ObjectMapper().readTree(in);
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    private Key key(double at, JsonNode k) {
        Way way = null;
        Look look;
        if (k.has("ride")) {
            var r = k.get("ride");
            way = new Way(r.get(0).asString(), r.get(1).asDouble(), r.get(2).asDouble(), r.get(3).asDouble());
            look = ride(way);
        } else if (k.has("p")) {
            var p = k.get("p");
            look = Look.air(p.get(0).asDouble(), p.get(1).asDouble(), p.get(2).asDouble(), p.get(3).asDouble(), p.get(4).asDouble(), p.get(5).asDouble());
        } else {
            look = Look.painter();
        }
        double time = k.get("t").asDouble();
        return new Key(at, new Scene(look, time, k.path("paint").asDouble(0), k.path("n").asDouble(0), k.path("o").asDouble(time), k.has("lx") ? 1 : 0, k.path("lx").asDouble(1), 0.5), way);
    }

    /** Somebody who drives along a way and looks where it goes. */
    private Look ride(Way way) {
        var points = rides.get(way.ride);
        double[] here = point(points, way.part * (points.length - 1));
        double x = 0, y = 0;
        for (int k = 4; k <= 28; k += 4) { // the next meters, so that the camera turns softly
            double[] a = point(points, way.part * (points.length - 1) + k), b = point(points, way.part * (points.length - 1) + k - 28);
            x += a[0] - b[0];
            y += a[1] - b[1];
        }
        return Look.street(here[0], here[1], here[2], Math.toDegrees(Math.atan2(x, y)) + way.turn, way.pitch);
    }

    private static double[] point(double[][] points, double at) {
        double a = Math.clamp(at, 0, points.length - 1.001);
        int i = (int) a;
        var p = new double[3];
        for (int k = 0; k < 3; k++) {
            p[k] = Look.mix(points[i][k], points[i + 1][k], a - i);
        }
        return p;
    }

    /** Where the rides begin, for a visitor who wants to drive. */
    Look start(String ride) {
        return rides.containsKey(ride) ? ride(new Way(ride, 0.04, 0, -4)) : null;
    }

    double takes() {
        return takes;
    }

    List<Chapter> chapters() {
        return chapters;
    }

    Chapter chapter(double seconds) {
        Chapter now = chapters.getFirst();
        for (var c : chapters) {
            now = !c.extra && c.from <= seconds ? c : now;
        }
        return now;
    }

    Scene at(double seconds) {
        int i = 0;
        while (i < keys.size() - 2 && seconds >= keys.get(i + 1).at) {
            i++;
        }
        Key a = keys.get(i), b = keys.get(i + 1);
        double f = Math.clamp((seconds - a.at) / (b.at - a.at), 0, 1), soft = Look.soft(f);
        boolean driving = a.way != null && b.way != null && a.way.ride.equals(b.way.ride);
        double go = driving ? drive(i, f) : soft;
        Look look = driving
            ? ride(new Way(a.way.ride, Look.mix(a.way.part, b.way.part, go), Look.mix(a.way.turn, b.way.turn, soft), Look.mix(a.way.pitch, b.way.pitch, soft)))
            : a.cuts(b) ? (b.way != null ? ride(new Way(b.way.ride, Math.max(0, b.way.part - 0.02 * (1 - go)), b.way.turn, b.way.pitch)) : b.scene.look().aside().toward(b.scene.look(), f * (2 - f)))
            : a.scene.look().toward(b.scene.look(), soft);
        double time = Look.mix(a.scene.time(), b.scene.time(), a.scene.time() >= 2 && b.scene.time() <= 6 ? f : soft); // the years pass evenly
        int window = Math.max(a.scene.window(), b.scene.window());
        double other = a.scene.window() == 1 ? a.scene.other() : b.scene.other();
        return new Scene(look, time, a.cuts(b) ? b.scene.paint() : Look.mix(a.scene.paint(), b.scene.paint(), soft), Look.mix(a.scene.night(), b.scene.night(), soft), other, window, Look.mix(a.scene.x(), b.scene.x(), soft), 0.5);
    }

    /** @return how many cuts there were until then */
    int cuts(double seconds) {
        int many = 0;
        for (int i = 0; i + 1 < keys.size() && keys.get(i).at <= seconds; i++) {
            many += keys.get(i).cuts(keys.get(i + 1)) ? 1 : 0;
        }
        return many;
    }

    /** A drive goes on evenly over several keys, and starts and ends softly. */
    private double drive(int i, double f) {
        boolean first = i == 0 || !same(keys.get(i - 1), keys.get(i)), last = i + 2 >= keys.size() || !same(keys.get(i + 1), keys.get(i + 2));
        double in = f * f * (2 - f), out = f * (1 + f - f * f); // these begin or end standing still, with the full speed at the other end
        return first && last ? f * f * (3 - 2 * f) : first ? in : last ? out : f;
    }

    private static boolean same(Key a, Key b) {
        return a.way != null && b.way != null && a.way.ride.equals(b.way.ride);
    }
}
