package demo.city;

/** All that makes a picture. @param paint how much of it is the painting of 1852 @param night from day to night @param other the time in the window @param window 0 none, 1 all to the right of x, 2 a circle around x, y, in parts of the width and height */
record Scene(Look look, double time, double paint, double night, double other, int window, double x, double y) {

    private static final double SUN = 0.012; // half as wide as it looks from here, a little more than it is
    private static final double RADIUS = 0.36; // of the circle, in parts of the height

    static Scene of(Look look, double time) {
        return new Scene(look, time, 0, 0, time, 0, 1, 0.5);
    }

    /** From high above the city is a model of paper, and close up it is built. */
    double built() {
        return paint > 0 || look.equals(Look.painter()) ? 0 : 1 - Time.smooth(180, 620, look.away());
    }

    /** @return the numbers that City wants. @param floor the eye stays above it */
    float[] view(double floor, int pictures) {
        double[] eye = look.eye(), axes = look.axes(), sun = {-0.62, -0.55, 0.60};
        if (pictures > 0) { // the sun is not a point, so shadows get softer the farther they fall
            double a = 2 * Math.PI * part(pictures, 5), r = SUN * Math.sqrt(part(pictures, 7));
            sun[0] += r * Math.cos(a) * 0.66;
            sun[1] -= r * Math.cos(a) * 0.75;
            sun[2] += r * Math.sin(a);
        }
        double s = 1 / Math.sqrt(sun[0] * sun[0] + sun[1] * sun[1] + sun[2] * sun[2]), w = Math.toRadians(Look.YAW);
        var view = new float[City.VIEW];
        put(view, 0, eye[0], eye[1], Math.max(eye[2], floor));
        put(view, 3, axes);
        put(view, 12, look.focal(), look.shift(), pictures == 0 ? 0 : part(pictures, 2) - 0.5, pictures == 0 ? 0 : part(pictures, 3) - 0.5, pictures);
        put(view, 17, paint, Math.sin(w), Math.cos(w), Look.FOCAL, Look.HORIZON, sun[0] * s, sun[1] * s, sun[2] * s, night);
        put(view, 26, window == 1 && x >= 1 ? 0 : window, x * City.WIDTH, y * City.HEIGHT, RADIUS * City.HEIGHT, built(), 0.12 + 0.88 * Time.smooth(150, 700, look.away()));
        put(view, City.TIME, new Time(time).numbers());
        put(view, City.OTHER, new Time(other).numbers());
        return view;
    }

    private static void put(float[] all, int at, double... numbers) {
        for (int i = 0; i < numbers.length; i++) {
            all[at + i] = (float) numbers[i];
        }
    }

    /** Numbers between 0 and 1 that are spread well. */
    private static double part(int i, int base) {
        double f = 1, all = 0;
        for (; i > 0; i /= base) {
            f /= base;
            all += f * (i % base);
        }
        return all;
    }
}
