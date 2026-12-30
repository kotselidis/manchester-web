package demo.city;

import io.quarkus.runtime.ShutdownEvent;
import io.quarkus.runtime.StartupEvent;
import jakarta.enterprise.event.Observes;
import jakarta.inject.Singleton;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;
import org.eclipse.microprofile.config.inject.ConfigProperty;
import org.jboss.logging.Logger;

/** Shows the film, or goes where the visitor wants. Only one thread talks to the GPU. */
@Singleton
public class Show {

    private static final Logger LOG = Logger.getLogger("City");
    private static final double SPEED = 13, FAST = 34, TURN = 75; // meters and degrees per second
    private static final double BODY = 0.9, EDGE = 1480; // meters: how close one comes to a wall, and how far from the middle

    /** What the visitor did since the last picture. @param play the film goes on, or stops @param at seconds of the film @param time see Time @param turn degrees: around, and up @param move part of the picture's height: to the right, and up @param zoom times as near @param go film, above, wyld, street: down where the camera looks, street: and the name of a ride, or a stop of the story @param drive the keys that are held: ahead, to the right, turning, fast; stays until it changes @param window 0 none, 1 split, 2 circle @param other the time in the window @param point where the window is, in parts of the width and height @param night 0 or 1 @param names whether all names are shown @param place go there, x and y in meters @param yaw where to look there, or null @param hello the page wants to know the chapters @param heard where the narrator is, in seconds of the film: the film waits for her */
    public record Wish(Boolean play, Double at, Double time, double[] turn, double[] move, Double zoom, String go, double[] drive, Integer window, Double other, double[] point, Double night, Boolean names, double[] place, Double yaw, Boolean hello, Double heard) {
    }

    /** @param mode film, air or street @param at seconds of the film, of so many @param chapter of the film, or the stop where the visitor is @param street its name today @param x, y meters from the middle @param yaw where the camera looks @param away how far away from what it looks at @param built how much the houses look built @param took milliseconds for the last picture @param cuts how often the view jumped: the page then blends from the picture before */
    public record State(String mode, double at, double of, String chapter, double time, int year, double other, int otherYear, int window, double[] point, double night, double paint, boolean playing, boolean names, String street, double x, double y, double yaw, double away, double built, List<Label> labels, List<Label> stops, double took, int wide, String gpu, int cuts) {
    }

    /** A building of a known year or a stop of the story, and where its roof is in the picture, in parts of the width and height. */
    public record Label(String id, String name, int year, double u, double v) {
    }

    record Frame(State state, byte[] picture) {
    }

    private enum Mode {
        FILM, AIR, STREET
    }

    @ConfigProperty(name = "quarkus.http.port")
    int port;

    private final ExecutorService one = Executors.newSingleThreadExecutor(Thread.ofPlatform().daemon().name("gpu").factory());
    private final Film film = new Film();
    private final Streets streets = new Streets();
    private volatile String trouble;
    private volatile boolean ready;
    private Painter painter;
    private String gpu;
    private Mode mode = Mode.FILM;
    private double at;
    private boolean playing, names;
    private Look look, wanted; // the visitor's camera, and where it goes
    private double time, wantedTime, night, wantedNight, other = 3, speed, side, spin;
    private double[] keys = new double[4], point = {0.5, 0.5};
    private int window;
    private String stop, street;
    private long last;
    private int cuts;
    private Look begin; // of a flight that goes by itself
    private double flown, flight, ease = 0.15;
    private double heard = -1;

    void start(@Observes StartupEvent event) {
        one.submit(() -> {
            try {
                painter = new Painter();
                painter.paint(film.at(0));
                gpu = Painter.gpu();
                ready = true;
                LOG.infof("Ready: http://localhost:%d", port);
            } catch (Throwable e) {
                trouble = "The GPU does not work: " + e.getMessage();
                LOG.error(trouble, e);
            }
        });
    }

    boolean ready() {
        return ready;
    }

    String doing() {
        return trouble == null ? "Unrolling the old maps" + Download.progress() : trouble;
    }

    Film film() {
        return film;
    }

    Frame frame(Wish wish) throws Exception {
        return one.submit(() -> {
            long now = System.nanoTime();
            double seconds = Math.min(mode == Mode.FILM ? 0.6 : 0.1, (now - last) / 1e9); // the film keeps its time even if the pictures come slowly
            last = now;
            if (wish != null) {
                obey(wish);
            }
            var scene = mode == Mode.FILM ? film(seconds) : visit(seconds);
            long start = System.nanoTime();
            var picture = painter.paint(scene, true);
            double took = (System.nanoTime() - start) / 1e6;
            return new Frame(state(scene, took), picture);
        }).get();
    }

    private State state(Scene s, double took) {
        double[] eye = s.look().eye();
        boolean low = s.look().away() < 10;
        street = low ? streets.name(eye[0], eye[1], street) : null;
        String chapter = mode == Mode.FILM ? film.chapter(at).id() : stop;
        return new State(mode.name().toLowerCase(), at, film.takes(), chapter, s.time(), year(s.time()), s.other(), year(s.other()), s.window() == 1 && s.x() >= 1 ? 0 : s.window(), new double[] {s.x(), s.y()}, s.night(), s.paint(), playing, names, street, eye[0], eye[1], s.look().yaw(), s.look().away(), s.built(), labels(s), stops(s), took, painter.wide(), gpu, cuts + (mode == Mode.FILM ? film.cuts(at) : 0));
    }

    private static int year(double time) {
        return (int) Math.round(new Time(time).year());
    }

    // ---- what the visitor wants

    private void obey(Wish wish) {
        names = wish.names == null ? names : wish.names;
        if ("film".equals(wish.go)) {
            cuts++;
            mode = Mode.FILM;
        }
        if (wish.at != null) {
            mode = Mode.FILM;
            playing = false;
            at = Math.clamp(wish.at, 0, film.takes());
            cuts += 100;
        }
        if (wish.play != null) {
            playing = wish.play;
            if (playing) {
                mode = Mode.FILM;
                at = at > film.takes() - 0.5 ? 0 : at;
            }
        }
        heard = wish.heard == null ? -1 : wish.heard;
        boolean goes = wish.go != null && !wish.go.equals("film") || wish.place != null;
        if (goes || wish.time != null || wish.turn != null || wish.move != null || wish.zoom != null || wish.window != null || wish.night != null || moves(wish.drive)) {
            leaveFilm();
        }
        if (mode == Mode.FILM) {
            return;
        }
        keys = wish.drive == null ? keys : wish.drive;
        wantedTime = wish.time == null ? wantedTime : Math.clamp(wish.time, 0, Time.END);
        wantedNight = wish.night == null ? wantedNight : Math.clamp(wish.night, 0, 1);
        window = wish.window == null ? window : wish.window;
        other = wish.other == null ? other : Math.clamp(wish.other, 0, Time.END);
        point = wish.point == null ? point : wish.point;
        if (wish.place != null) {
            goTo(wish.place[0], wish.place[1], wish.yaw);
        } else if (goes) {
            go(wish.go);
        }
        if (mode == Mode.STREET && moves(keys)) {
            stop = null;
        }
        if (mode == Mode.STREET && wish.turn != null) {
            double[] eye = look.eye();
            look = wanted = Look.street(eye[0], eye[1], eye[2] - Look.EYES, look.yaw() + wish.turn[0], Math.clamp(look.pitch() + wish.turn[1], -75, 60));
        } else if (mode == Mode.AIR && (wish.turn != null || wish.move != null || wish.zoom != null)) {
            fly(wish);
        }
    }

    private static boolean moves(double[] drive) {
        return drive != null && (drive[0] != 0 || drive[1] != 0 || drive[2] != 0);
    }

    /** The visitor takes over from where the film is. */
    private void leaveFilm() {
        if (mode != Mode.FILM) {
            return;
        }
        playing = false;
        var now = film.at(at);
        look = now.look().equals(Look.painter()) ? Look.air(0, 200, 35, now.look().yaw(), 30, 1500) : now.look();
        wanted = look;
        time = wantedTime = now.time();
        night = wantedNight = now.night();
        window = 0;
        stop = null;
        speed = side = spin = 0;
        keys = new double[4];
        mode = look.away() < 10 ? Mode.STREET : Mode.AIR;
    }

    private void goTo(double x, double y, Double yaw) {
        stop = null;
        speed = side = spin = 0;
        x = Math.clamp(x, -1300, 1300);
        y = Math.clamp(y, -1300, 1300);
        if (mode == Mode.STREET) {
            travel(street(x, y, yaw == null ? look.yaw() : yaw, yaw == null ? -4 : 4));
        } else {
            travel(Look.air(x, y, 35, wanted.yaw(), 30, Math.min(wanted.away(), 700)));
        }
    }

    /** Flies there calmly. If that would take too long, or goes between the air and the street, the picture changes softly instead. */
    private void travel(Look to) {
        wanted = to;
        double feels = look.distance(to);
        boolean low = look.away() < 10, down = to.away() < 10;
        if (low || down || look.focal() != to.focal() || feels > 2.6) {
            cuts++;
            look = down ? to : to.aside();
            begin = down ? null : look;
            flight = 3.5;
        } else {
            begin = look;
            flight = Math.max(1.4, feels * 1.9 / 0.8);
        }
        flown = 0;
    }

    private void go(String where) {
        stop = null;
        speed = side = spin = 0;
        if (where.startsWith("street")) {
            Look to = where.contains(":") ? film.start(where.substring(where.indexOf(':') + 1)) : null;
            if (to == null) {
                double[] eye = mode == Mode.STREET ? look.eye() : new double[] {wanted.x(), wanted.y()};
                to = Look.street(eye[0], eye[1], 0, wanted.yaw(), -4);
            }
            double[] eye = to.eye();
            travel(street(eye[0], eye[1], to.yaw(), to.pitch()));
            mode = Mode.STREET;
            return;
        }
        mode = Mode.AIR;
        if (where.equals("above")) {
            travel(Look.air(0, 0, 35, 0, 60, 2300));
        } else if (where.equals("up")) {
            double[] eye = look.eye();
            travel(Look.air(eye[0], eye[1], 35, look.yaw(), 30, 480));
        } else if (where.equals("wyld")) {
            travel(Look.painter());
        } else {
            for (var c : film.chapters()) {
                if (c.id().equals(where) && c.pin() != null) {
                    var s = c.last();
                    double[] eye = s.look().eye();
                    stop = where;
                    wantedTime = s.time();
                    wantedNight = s.night();
                    boolean low = s.look().away() < 10;
                    mode = low ? Mode.STREET : Mode.AIR;
                    travel(low ? street(eye[0], eye[1], s.look().yaw(), s.look().pitch()) : s.look());
                }
            }
        }
    }

    private void fly(Wish wish) {
        if (begin != null) { // the visitor takes over
            begin = null;
            wanted = look;
        }
        var w = wanted.focal() > 1. * City.WIDTH ? look = Look.air(0, 200, 35, wanted.yaw(), 30, 1500) : wanted;
        double yaw = w.yaw(), pitch = w.pitch(), x = w.x(), y = w.y(), away = w.away();
        if (wish.turn != null) {
            yaw += wish.turn[0];
            pitch = Math.clamp(pitch + wish.turn[1], 2, 88);
        }
        if (wish.zoom != null) {
            away = Math.clamp(away / wish.zoom, 90, 2900);
        }
        if (wish.move != null) {
            double a = Math.toRadians(yaw), size = away * City.HEIGHT / w.focal();
            x += size * (wish.move[0] * Math.cos(a) + wish.move[1] * Math.sin(a));
            y += size * (wish.move[1] * Math.cos(a) - wish.move[0] * Math.sin(a));
        }
        wanted = Look.air(Math.clamp(x, -1300, 1300), Math.clamp(y, -1300, 1300), Math.min(w.z(), 45), yaw, pitch, away);
    }

    // ---- from picture to picture

    private Scene film(double seconds) {
        if (playing) {
            // the voice leads, and the film runs a little faster or slower until both are together
            double pace = heard < 0 || Math.abs(heard - at) > 6 ? 1 : Math.clamp(1 + (heard - at) * 1.5, 0.3, heard - at > 1 ? 3 : 1.7);
            at = Math.min(film.takes(), at + seconds * pace);
            playing = at < film.takes();
        }
        return film.at(at);
    }

    private Scene visit(double seconds) {
        time = near(time, wantedTime, 1 - Math.exp(-seconds * 2.6));
        night = near(night, wantedNight, 1 - Math.exp(-seconds * 2.6));
        if (mode == Mode.STREET && look.away() < 1.5) {
            drive(seconds);
        } else {
            if (mode == Mode.AIR && moves(keys)) { // the keys also work in the air
                begin = null;
                double a = Math.toRadians(wanted.yaw()), go = wanted.away() * (keys[3] > 0 ? 1.6 : 0.8) * seconds;
                wanted = Look.air(Math.clamp(wanted.x() + go * (keys[0] * Math.sin(a) + keys[1] * Math.cos(a)), -1300, 1300), Math.clamp(wanted.y() + go * (keys[0] * Math.cos(a) - keys[1] * Math.sin(a)), -1300, 1300),
                    wanted.z(), wanted.yaw() + keys[2] * TURN * seconds, wanted.pitch(), Math.min(wanted.away(), 2900));
                stop = null;
            }
            if (begin != null) {
                flown = Math.min(flight, flown + seconds);
                look = begin.toward(wanted, Look.soft(flown / flight));
                begin = flown < flight ? begin : null;
                return new Scene(look, time, 0, night, window == 0 ? time : other, window, window == 0 ? 1 : point[0], point[1]);
            }
            ease = Math.min(1, ease + seconds * 1.5); // it also starts softly
            var next = look.toward(wanted, 1 - Math.exp(-seconds * 3.2 * ease));
            double left = Math.abs(Math.log(next.away() / wanted.away())) + Math.hypot(next.x() - wanted.x(), next.y() - wanted.y()) / 100 + Math.abs(Math.IEEEremainder(next.yaw() - wanted.yaw(), 360)) + Math.abs(next.pitch() - wanted.pitch());
            look = left < 0.02 ? wanted : next;
            ease = left < 0.02 ? 0.15 : ease;
        }
        return new Scene(look, time, 0, night, window == 0 ? time : other, window, window == 0 ? 1 : point[0], point[1]);
    }

    private static double near(double now, double to, double f) {
        return Math.abs(to - now) < 0.002 ? to : now + (to - now) * f;
    }

    /** One moment of driving: faster and slower softly, and never through a wall. */
    private void drive(double seconds) {
        look = look.away() == Look.NEAR ? look : wanted;
        double soft = 1 - Math.exp(-seconds * 4), most = keys[3] > 0 ? FAST : SPEED;
        speed += (keys[0] * most - speed) * soft;
        side += (keys[1] * most * 0.6 - side) * soft;
        spin += (keys[2] * TURN - spin) * (1 - Math.exp(-seconds * 8));
        double[] eye = look.eye();
        double yaw = look.yaw() + spin * seconds, a = Math.toRadians(yaw), x = eye[0], y = eye[1];
        double dx = (speed * Math.sin(a) + side * Math.cos(a)) * seconds, dy = (speed * Math.cos(a) - side * Math.sin(a)) * seconds;
        if (Math.abs(speed) + Math.abs(side) + Math.abs(spin) < 0.02) {
            speed = side = spin = 0;
            if (free(x, y)) {
                return;
            }
        }
        if (!free(x, y)) { // another time, and a house stands here
            double[] out = nearest(x, y);
            double f = 1 - Math.exp(-seconds * 6);
            x += Math.abs(out[0] - x) < 0.05 ? out[0] - x : (out[0] - x) * f;
            y += Math.abs(out[1] - y) < 0.05 ? out[1] - y : (out[1] - y) * f;
        } else {
            int parts = 1 + (int) (Math.hypot(dx, dy) / 0.4);
            for (int i = 0; i < parts; i++) {
                double nx = x + dx / parts, ny = y + dy / parts;
                if (free(nx, ny)) {
                    x = nx;
                    y = ny;
                } else if (free(nx, y)) { // along the wall
                    x = nx;
                    speed *= 0.97;
                } else if (free(x, ny)) {
                    y = ny;
                    speed *= 0.97;
                } else {
                    speed *= 0.5;
                    side *= 0.5;
                }
            }
        }
        x = Math.clamp(x, -EDGE, EDGE);
        y = Math.clamp(y, -EDGE, EDGE);
        double floor = painter.ground(x, y), before = look.eye()[2] - Look.EYES;
        look = wanted = Look.street(x, y, before + (floor - before) * (1 - Math.exp(-seconds * 9)), yaw, look.pitch());
    }

    private Look street(double x, double y, double yaw, double pitch) {
        double[] at = free(x, y) ? new double[] {x, y} : nearest(x, y);
        return Look.street(at[0], at[1], painter.ground(at[0], at[1]), yaw, pitch);
    }

    /** Whether somebody can stand there, in both times if two are shown. */
    private boolean free(double x, double y) {
        for (int i = 0; i < 9; i++) {
            double a = i * Math.PI / 4, r = i == 8 ? 0 : BODY;
            double px = x + r * Math.cos(a), py = y + r * Math.sin(a);
            if (painter.standing(px, py, City.TIME) > 1.2 || window > 0 && painter.standing(px, py, City.OTHER) > 1.2) {
                return false;
            }
        }
        return true;
    }

    private double[] nearest(double x, double y) {
        for (double r = 1; r < 200; r += 1.5) {
            int many = 8 + (int) (r * 2);
            for (int i = 0; i < many; i++) {
                double a = 2 * Math.PI * i / many, px = x + r * Math.cos(a), py = y + r * Math.sin(a);
                if (Math.abs(px) < EDGE && Math.abs(py) < EDGE && free(px, py)) {
                    return new double[] {px, py};
                }
            }
        }
        return new double[] {x, y};
    }

    // ---- the names in the picture

    private record Seen(Label label, double away) {
    }

    /** While the years pass, the names of the buildings that came last; or all of them that stand, the near ones first. */
    private List<Label> labels(Scene s) {
        boolean passing = mode == Mode.FILM && s.time() > 3 && s.time() < 4;
        if (s.paint() > 0 || !names && !passing || s.window() > 0 && s.x() < 1) {
            return List.of();
        }
        double year = new Time(s.time()).year();
        var all = new ArrayList<Seen>();
        for (var d : painter.land().dated()) {
            if (d.name().isEmpty() || d.year() > year || !names && d.year() < year - 14) {
                continue;
            }
            double[] at = s.look().seen(d.x(), d.y(), painter.ground(d.x(), d.y()) + painter.land().roof(d));
            if (at != null && inside(at) && (s.look().away() > 10 || at[2] < 450)) {
                all.add(new Seen(new Label(null, d.name(), d.year(), at[0], at[1]), at[2]));
            }
        }
        all.sort(names ? Comparator.comparingDouble(Seen::away) : Comparator.comparingInt((Seen a) -> -a.label.year));
        return apart(all, names ? 16 : 5);
    }

    private static boolean inside(double[] at) {
        return at[0] > 0.02 && at[0] < 0.86 && at[1] > 0.17 && at[1] < 0.76;
    }

    private static List<Label> apart(List<Seen> all, int most) {
        var labels = new ArrayList<Label>();
        for (var s : all) { // none over another
            if (labels.size() < most && labels.stream().noneMatch(l -> Math.abs(l.u - s.label.u) < 0.13 && Math.abs(l.v - s.label.v) < 0.05)) {
                labels.add(s.label);
            }
        }
        return labels;
    }

    /** The stops of the story; in the film the one it tells of. */
    private List<Label> stops(Scene s) {
        if (s.paint() > 0 || names) {
            return List.of();
        }
        boolean low = s.look().away() < 10;
        String now = mode == Mode.FILM ? film.chapter(at).id() : stop;
        var all = new ArrayList<Seen>();
        for (var c : film.chapters()) {
            boolean it = c.id().equals(now);
            if (c.pin() == null || mode == Mode.FILM && !it) {
                continue;
            }
            double[] p = c.pin(), at = s.look().seen(p[0], p[1], painter.ground(p[0], p[1]) + p[2]);
            if (at != null && inside(at) && (!low || at[2] < 320)) {
                all.add(new Seen(new Label(c.id(), c.name(), 0, at[0], at[1]), it ? 0 : at[2]));
            }
        }
        all.sort(Comparator.comparingDouble(Seen::away));
        return apart(all, 14);
    }

    void stop(@Observes ShutdownEvent event) throws InterruptedException {
        one.submit(() -> {
            if (painter != null) {
                painter.close();
            }
        });
        one.shutdown();
        one.awaitTermination(5, TimeUnit.SECONDS);
    }
}
