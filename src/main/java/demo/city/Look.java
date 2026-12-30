package demo.city;

/** Where the camera is: it looks at a place, x meters to the east of the middle, y to the north and z above the sea, from so far away. @param yaw degrees from north @param pitch degrees down @param focal in pixels @param shift how far the middle of the picture is moved down, in pixels */
record Look(double x, double y, double z, double yaw, double pitch, double away, double focal, double shift) {

    /** On Kersal Moor, where William Wyld painted. The exact place, the height of his eyes and the width of his view are estimates: they put the cathedral and the spire of St John's in Salford where he has a tower and a spire. */
    static final double[] WYLD = {-2500, 3900, 72};
    static final double YAW = 150.3, FOCAL = 2982, HORIZON = 899; // degrees from north, pixels of the painting
    static final double EYES = 1.7, NEAR = 1; // meters: the eyes of somebody in the street, and how far ahead the place is that they look at
    private static final double FAR_AWAY = 3400, WIDE = City.WIDTH / 1600.; // the numbers below are for pictures of 1600 pixels

    static Look air(double x, double y, double z, double yaw, double pitch, double away) {
        return new Look(x, y, z, yaw, pitch, away, 1150 * WIDE, 30 * WIDE);
    }

    /** Somebody in the street. @param z of the ground */
    static Look street(double x, double y, double z, double yaw, double pitch) {
        double a = Math.toRadians(yaw), p = Math.toRadians(pitch);
        return new Look(x + NEAR * Math.sin(a) * Math.cos(p), y + NEAR * Math.cos(a) * Math.cos(p), z + EYES - NEAR * Math.sin(p), yaw, pitch, NEAR, 900 * WIDE, 0);
    }

    static Look painter() {
        double a = Math.toRadians(YAW);
        return new Look(WYLD[0] + FAR_AWAY * Math.sin(a), WYLD[1] + FAR_AWAY * Math.cos(a), WYLD[2], YAW, 0, FAR_AWAY, FOCAL * City.WIDTH / City.SHEET_W, 41 * WIDE);
    }

    private static final double WIDER = 1.3; // how much a flight likes to go up instead of far

    /** A flight that always feels equally fast: it goes up a little for a long way, and never rushes past the ground when it is near. */
    Look toward(Look o, double f) {
        double far = Math.hypot(o.x - x, o.y - y), part = f, high = away * Math.pow(o.away / away, f);
        if (far > 0.001 * Math.min(away, o.away)) {
            double r0 = first(o, far), s = r0 + f * (last(o, far) - r0);
            high = away * Math.cosh(r0) / Math.cosh(s);
            part = away / (WIDER * WIDER) * (Math.cosh(r0) * Math.tanh(s) - Math.sinh(r0)) / far;
        }
        double turn = Math.IEEEremainder(o.yaw - yaw, 360);
        return new Look(mix(x, o.x, part), mix(y, o.y, part), mix(z, o.z, f), yaw + turn * f, mix(pitch, o.pitch, f), high, mix(focal, o.focal, f), mix(shift, o.shift, f));
    }

    // the smooth way between two views by van Wijk and Nuij, 2003
    private double first(Look o, double far) {
        double q = WIDER * WIDER, b = (o.away * o.away - away * away + q * q * far * far) / (2 * away * q * far);
        return -asinh(b);
    }

    private double last(Look o, double far) {
        double q = WIDER * WIDER, b = (o.away * o.away - away * away - q * q * far * far) / (2 * o.away * q * far);
        return -asinh(b);
    }

    private static double asinh(double b) {
        return Math.signum(b) * Math.log(Math.abs(b) + Math.sqrt(b * b + 1));
    }

    /** @return how long a flight feels: 1 is once closer by a factor of e, or past most of what is in the picture, or a turn by 25 degrees */
    double distance(Look o) {
        double far = Math.hypot(o.x - x, o.y - y);
        double way = far > 0.001 * Math.min(away, o.away) ? Math.abs(last(o, far) - first(o, far)) / WIDER : Math.abs(Math.log(o.away / away));
        return Math.max(way, Math.max(Math.abs(Math.IEEEremainder(o.yaw - yaw, 360)) / 25, Math.abs(o.pitch - pitch) / 18));
    }

    static double soft(double f) {
        double g = Math.clamp(f, 0, 1);
        return g * g * g * (10 + g * (6 * g - 15));
    }

    /** @return the same view, from a little further away and to the side: a calm move into a view begins there */
    Look aside() {
        return away < 10 ? this : new Look(x, y, z, yaw - 7, pitch, away * 1.1, focal, shift);
    }

    static double mix(double a, double b, double f) {
        return a + (b - a) * f;
    }

    /** To the right, up and ahead. */
    double[] axes() {
        double a = Math.toRadians(yaw), p = Math.toRadians(pitch);
        double[] ahead = {Math.sin(a) * Math.cos(p), Math.cos(a) * Math.cos(p), -Math.sin(p)}, right = {Math.cos(a), -Math.sin(a), 0};
        return new double[] {right[0], right[1], 0, right[1] * ahead[2], -right[0] * ahead[2], right[0] * ahead[1] - right[1] * ahead[0], ahead[0], ahead[1], ahead[2]};
    }

    double[] eye() {
        double a = Math.toRadians(yaw), p = Math.toRadians(pitch);
        return new double[] {x - away * Math.sin(a) * Math.cos(p), y - away * Math.cos(a) * Math.cos(p), z + away * Math.sin(p)};
    }

    /** @return where a place is in the picture, in parts of its width and height, and how far away; or null if it is outside */
    double[] seen(double px, double py, double pz) {
        double[] e = eye(), m = axes();
        double dx = px - e[0], dy = py - e[1], dz = pz - e[2];
        double ahead = dx * m[6] + dy * m[7] + dz * m[8];
        if (ahead < 1) {
            return null;
        }
        double u = 0.5 + focal * (dx * m[0] + dy * m[1]) / ahead / City.WIDTH, v = 0.5 + (shift - focal * (dx * m[3] + dy * m[4] + dz * m[5]) / ahead) / City.HEIGHT;
        return u > 0 && u < 1 && v > 0 && v < 1 ? new double[] {u, v, ahead} : null;
    }
}
