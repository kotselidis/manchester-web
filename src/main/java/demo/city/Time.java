package demo.city;

/** Which time it is. A whole number is a time that is mapped or measured: about 1650, 1809, 1850, 1889, about 1955, 2002, 2020 and today. Between two of them the years go on, and the later one takes over. */
record Time(double at) {

    static final int[] YEARS = {1650, 1809, 1850, 1889, 1955, 2002, 2020, 2026};
    static final double END = YEARS.length - 1;
    private static final double[][] TAKES_OVER = {{0.50, 0.96}, {0.50, 0.96}, {0.50, 0.96}, {0.80, 0.99}}; // on the way from one plan to the next
    private static final double MEASURED = 4.7; // the years have come to 2002, and the measured city follows

    static double smooth(double from, double to, double v) {
        double f = Math.clamp((v - from) / (to - from), 0, 1);
        return f * f * (3 - 2 * f);
    }

    /** The year. The first two maps are so far apart that it is only the way from one to the next. */
    double year() {
        int i = Math.clamp((int) at, 0, YEARS.length - 2);
        double f = Math.min(1, at - i);
        f = i == 0 ? Math.max(0, f - 0.7) / 0.3 : i == 4 ? Math.min(1, f / (MEASURED - 4)) : f;
        return YEARS[i] + (YEARS[i + 1] - YEARS[i]) * f;
    }

    /** The year in the steps of the data: 1 is 1650 or before, 2 is before 1768, then one step for each year until 2020. */
    double step() {
        if (at < 0.7) {
            return smooth(0.06, 0.32, at);
        }
        double y = year();
        return Math.min(255, y < 1768 ? 1 + 2 * (y - YEARS[0]) / (1768 - YEARS[0]) : y - 1765);
    }

    /** The part of a time in the numbers for City. A new plan's houses grow before the old ones sink, so that what is on both stays. */
    double[] numbers() {
        var all = new double[City.INK + City.PLANS];
        double left = 1;
        for (int k = City.PLANS - 1; k >= 0; k--) {
            double comes = k == 0 ? smooth(0.06, 0.32, at) : over(k - 1, 0, 0.6), goes = k == City.PLANS - 1 ? 0 : over(k, 0.5, 1);
            all[k] = comes * (1 - goes);
            double ink = k == 0 ? 1 : over(k - 1, 0.1, 0.9);
            all[City.INK + k] = left * ink;
            left *= 1 - ink;
        }
        all[City.YEAR] = step();
        all[City.REACH] = at <= MEASURED ? 0 : 2900 * Math.pow(Math.min(1, (at - MEASURED) / (0.98 * (5 - MEASURED))), 1.4);
        all[City.LATE] = smooth(6, 7, at);
        all[City.DAY] = smooth(MEASURED, 4.92, at);
        return all;
    }

    private double over(int plan, double from, double to) {
        double a = TAKES_OVER[plan][0], b = TAKES_OVER[plan][1];
        return smooth(plan + a + (b - a) * from, plan + a + (b - a) * to, at);
    }
}
