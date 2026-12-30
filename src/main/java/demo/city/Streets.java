package demo.city;

import java.io.IOException;
import java.io.UncheckedIOException;
import java.util.ArrayList;
import java.util.List;
import tools.jackson.databind.ObjectMapper;

/** The names of today's streets. */
final class Streets {

    private record Piece(String name, double ax, double ay, double bx, double by) {
    }

    private static final double NEAR = 18; // meters
    private final List<Piece> pieces = new ArrayList<>();

    Streets() {
        try (var in = Streets.class.getResourceAsStream("/data/streets.json")) {
            for (var street : new ObjectMapper().readTree(in)) {
                var line = street.get(1);
                for (int i = 1; i < line.size(); i++) {
                    var a = line.get(i - 1);
                    var b = line.get(i);
                    pieces.add(new Piece(street.get(0).asString(), a.get(0).asDouble(), a.get(1).asDouble(), b.get(0).asDouble(), b.get(1).asDouble()));
                }
            }
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    /** @return the name of the street in a place, or null. @param before the last one, which stays a little longer */
    String name(double x, double y, String before) {
        double best = NEAR;
        String name = null;
        for (var p : pieces) {
            double dx = p.bx - p.ax, dy = p.by - p.ay;
            double f = Math.clamp(((x - p.ax) * dx + (y - p.ay) * dy) / Math.max(1e-6, dx * dx + dy * dy), 0, 1);
            double away = Math.hypot(x - p.ax - f * dx, y - p.ay - f * dy) - (p.name.equals(before) ? 4 : 0);
            if (away < best) {
                best = away;
                name = p.name;
            }
        }
        return name;
    }
}
