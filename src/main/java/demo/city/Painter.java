package demo.city;

import java.lang.foreign.MemorySegment;
import java.lang.foreign.ValueLayout;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import togo.web.Resources;
import uk.ac.manchester.tornado.api.GridScheduler;
import uk.ac.manchester.tornado.api.KernelContext;
import uk.ac.manchester.tornado.api.TaskGraph;
import uk.ac.manchester.tornado.api.TornadoExecutionPlan;
import uk.ac.manchester.tornado.api.WorkerGrid1D;
import uk.ac.manchester.tornado.api.enums.DataTransferMode;
import uk.ac.manchester.tornado.api.exceptions.TornadoExecutionPlanException;
import uk.ac.manchester.tornado.api.types.arrays.FloatArray;
import uk.ac.manchester.tornado.api.types.arrays.IntArray;
import uk.ac.manchester.tornado.api.types.arrays.TornadoNativeArray;

/** Has the GPU draw the pictures. */
final class Painter implements AutoCloseable {

    private static final int PIXELS = City.WIDTH * City.HEIGHT, LOCAL = 64, ENOUGH = 48, SMALLEST = 1200;
    private static final float TREES = 45; // meters: no tree is higher
    private static final double BRIGHT = 0.36; // how bright a picture is in the middle, if it was darker
    private static final double IN_TIME = 13; // milliseconds: most screens want 60 pictures a second, and each one also has to travel to the page

    private final Land land = Land.read();
    private final FloatArray view = new FloatArray(City.VIEW);
    private final IntArray picture = new IntArray(PIXELS);
    private final TornadoExecutionPlan plan;
    private final Map<String, WorkerGrid1D> workers = new HashMap<>();
    private Scene before;
    private final float[][] built = new float[2][]; // of which times the heights are on the GPU
    private float[] last; // the eye, and 13 more numbers of the view of the last picture
    private float[] lastTimes;
    private float hills; // the highest ground of the city
    private int frame;
    private double expose = 1;
    private int pictures, wide = City.WIDTH, tall = City.HEIGHT, moving = City.WIDTH;
    private double usual = IN_TIME; // milliseconds for a full picture
    private byte[] ready;
    private List<TornadoNativeArray> sent; // what only the GPU needs, until it has it

    Painter() {
        for (int i = 0; i < City.CELLS; i++) {
            hills = Math.max(hills, land.ground().get(i));
        }
        var high = new FloatArray(City.HIGH);
        IntArray shapes = land.shapes().cells();
        FloatArray forms = land.shapes().forms();
        var light = new FloatArray(3 * PIXELS);
        var depth = new FloatArray(PIXELS);
        var sum = new FloatArray(3 * PIXELS);
        var matte = new FloatArray(4 * PIXELS);
        var glow = new FloatArray(City.NOTES + 2 * City.GLOW * City.SQUARES);
        var soft = new FloatArray(6 * City.SQUARES);
        var graph = new TaskGraph("city")
                .transferToDevice(DataTransferMode.FIRST_EXECUTION, land.ground(), land.things(), shapes, forms, land.photo(), land.walls(), land.far(), land.farPhoto(), land.sheet(), high, light, depth, sum, matte, glow, soft)
                .transferToDevice(DataTransferMode.EVERY_EXECUTION, view)
                .task("build", City::build, new KernelContext(), view, land.ground(), land.things(), shapes, forms, high)
                .task("small", City::highest, new KernelContext(), view, high, 0, City.BLOCKS, City.SIDE, City.SMALL, 8)
                .task("big", City::highest, new KernelContext(), view, high, City.BLOCKS, City.HUGE, City.SMALL, City.BIG, 8)
                .task("draw", City::draw, new KernelContext(), view, high, land.ground(), land.things(), shapes, forms, land.photo(), land.walls(), land.far(), land.farPhoto(), land.sheet(), light, depth, matte)
                .task("gather", City::gather, new KernelContext(), view, high, land.ground(), land.things(), shapes, forms, land.photo(), land.walls(), depth, matte, glow)
                .task("soft1", City::soften, new KernelContext(), view, glow, soft, 0, 1)
                .task("soft2", City::soften, new KernelContext(), view, glow, soft, 1, 2)
                .task("soft3", City::soften, new KernelContext(), view, glow, soft, 2, 5)
                .task("shine", City::shine, new KernelContext(), view, light, depth, matte, glow, soft)
                .task("develop", City::develop, new KernelContext(), view, light, depth, sum, picture)
                .transferToHost(DataTransferMode.EVERY_EXECUTION, picture);
        sent = List.of(land.photo(), land.walls(), land.farPhoto(), land.sheet(), high, light, depth, sum, matte, glow, soft);
        var grids = new GridScheduler();
        threads(grids, "city.build", 3 * City.CELLS);
        threads(grids, "city.small", 3 * City.SMALL * City.SMALL);
        threads(grids, "city.big", 3 * City.BIG * City.BIG);
        for (String task : List.of("gather", "soft1", "soft2", "soft3")) {
            threads(grids, "city." + task, City.SQUARES);
        }
        for (String task : List.of("draw", "shine", "develop")) {
            threads(grids, "city." + task, PIXELS);
        }
        plan = new TornadoExecutionPlan(graph.snapshot());
        plan.withGridScheduler(grids);
    }

    private void threads(GridScheduler grids, String task, int total) {
        var grid = new WorkerGrid1D((total + LOCAL - 1) / LOCAL * LOCAL);
        grid.setLocalWork(LOCAL, 1, 1);
        grids.addWorkerGrid(task, grid);
        workers.put(task.substring(5), grid);
    }

    /** Only as many threads as there is something to do for, and at least one group. */
    private void busy(String task, int total) {
        workers.get(task).setGlobalWork(Math.max(LOCAL, (total + LOCAL - 1) / LOCAL * LOCAL), 1, 1);
    }

    byte[] paint(Scene now) {
        return paint(now, false);
    }

    /** While nothing moves, each picture makes the edges smoother, until that is good enough. @param quick a picture of something that moves may be smaller, so that the next one comes in time */
    byte[] paint(Scene now, boolean quick) {
        boolean still = now.equals(before);
        if (still && pictures >= ENOUGH) {
            return ready;
        }
        int size = quick && !still ? moving : City.WIDTH;
        pictures = still && size == wide ? pictures + 1 : 0;
        before = now;
        wide = size;
        tall = Math.round(size * (float) City.HEIGHT / City.WIDTH / 8) * 8;
        double[] eye = now.look().eye();
        float[] numbers = now.view(ground(eye[0], eye[1]) + (now.look().away() < 10 ? 0.5 : 1.6), pictures);
        float across = (float) wide / City.WIDTH, down = (float) tall / City.HEIGHT;
        for (int i : new int[] {12, 27, 29}) {
            numbers[i] *= across;
        }
        numbers[13] *= down;
        numbers[28] *= down;
        numbers[City.WIDE] = wide;
        numbers[City.TALL] = tall;
        numbers[City.STRETCH] = down / across;
        numbers[City.AGAIN] = built[0] == null ? 7 : 0; // which heights the GPU has to make again: those of the time, of the other time, and of the places outside
        for (int i = 0; i < 2; i++) {
            float[] time = Arrays.copyOfRange(numbers, i == 0 ? City.TIME : City.OTHER, i == 0 ? City.OTHER : City.BEFORE);
            if (!Arrays.equals(time, built[i]) && (built[i] == null || i == 0 || numbers[City.WINDOW] > 0)) {
                numbers[City.AGAIN] = (int) numbers[City.AGAIN] | 1 << i;
                built[i] = time;
            }
        }
        follow(numbers);
        numbers[City.EXPOSE] = (float) expose;
        numbers[City.HIGHEST] = tallest(numbers);
        for (int i = 0; i < numbers.length; i++) {
            view.set(i, numbers[i]);
        }
        boolean again = numbers[City.AGAIN] > 0;
        busy("build", again ? 3 * City.CELLS : 0);
        busy("small", again ? 3 * City.SMALL * City.SMALL : 0);
        busy("big", again ? 3 * City.BIG * City.BIG : 0);
        for (String task : List.of("draw", "shine", "develop")) {
            busy(task, wide * tall);
        }
        for (String task : List.of("gather", "soft1", "soft2", "soft3")) {
            busy(task, wide * tall / 4);
        }
        long start = System.nanoTime();
        plan.execute();
        if (sent != null) { // a page cannot have as much memory as a program
            sent.forEach(Resources::giveBack);
            sent = null;
        }
        if (quick && !still) {
            pace((System.nanoTime() - start) / 1e6);
        }
        ready = new byte[4 * wide * tall];
        MemorySegment.copy(picture.getSegment(), ValueLayout.JAVA_BYTE, 0, ready, 0, ready.length);
        expose(now, numbers[City.KEEP] == 0);
        return ready;
    }

    /** Above this height a ray that goes up meets nothing more, in the times of a picture. */
    private float tallest(float[] numbers) {
        float most = hills + 1;
        for (int t : new int[] {City.TIME, City.OTHER}) {
            float reach = numbers[t + City.REACH];
            most = Math.max(most, reach > 0 ? hills + TREES : 0);
            for (int layer = 0; layer < City.LAYERS; layer++) {
                boolean shown = layer == 0 || (layer == 1 ? reach > 0 : layer == 2 ? numbers[t + City.LATE] > 0 : numbers[t + layer - 3] > 0);
                most = shown ? Math.max(most, land.shapes().tallest()[layer] + 1) : most;
            }
        }
        return most;
    }

    /** Like an eye, the picture gets used to a dark street. @param jump at once, because the camera is somewhere else */
    private void expose(Scene now, boolean jump) {
        double sum = 0;
        int many = 0;
        for (int i = 0; i + 3 < ready.length; i += 4 * 997) {
            sum += (ready[i] & 255) + 2 * (ready[i + 1] & 255) + (ready[i + 2] & 255);
            many++;
        }
        double mean = sum / many / 4 / 255, most = 1 + 0.9 * now.built() * (1 - now.night());
        double best = Math.clamp(expose * Math.pow(BRIGHT / Math.max(0.02, mean), 1.6), 1, most);
        expose += (best - expose) * (jump ? 1 : 0.07);
    }

    /** Tells the GPU where the camera was in the last picture, and of how many pictures it may keep the light. */
    private void follow(float[] numbers) {
        var now = new float[17];
        System.arraycopy(numbers, 0, now, 0, 14);
        System.arraycopy(numbers, City.WIDE, now, 14, 3);
        float[] times = Arrays.copyOfRange(numbers, City.TIME, City.BEFORE);
        times = Arrays.copyOf(times, times.length + 2);
        times[times.length - 2] = numbers[25]; // the night
        times[times.length - 1] = numbers[City.WINDOW];
        boolean jump = last == null || Math.hypot(now[0] - last[0], Math.hypot(now[1] - last[1], now[2] - last[2])) > 60;
        numbers[City.FRAME] = frame++;
        numbers[City.KEEP] = jump ? 0 : Arrays.equals(times, lastTimes) ? 40 : 6;
        if (last != null) {
            System.arraycopy(last, 0, numbers, City.BEFORE, last.length);
        }
        last = now;
        lastTimes = times;
    }

    /** Finds the size at which a picture is ready before the screen wants the next one. */
    private void pace(double took) {
        usual += (took * City.WIDTH * City.WIDTH / wide / wide - usual) * (took > 1.3 * IN_TIME ? 0.3 : 0.08); // what a full picture would take
        double best = Math.clamp(City.WIDTH * Math.sqrt(IN_TIME / usual), SMALLEST, City.WIDTH);
        if (Math.abs(best - moving) > 0.05 * moving || best == City.WIDTH) { // small changes are not worth it
            moving = (int) Math.round(best / 8) * 8;
        }
    }

    int wide() {
        return wide;
    }

    Land land() {
        return land;
    }

    double ground(double x, double y) {
        double half = City.SIDE / 2.0, wide = City.FAR * City.CELL / 2.0;
        if (Math.abs(x) < half && Math.abs(y) < half) {
            return land.ground().get((int) (half - y) * City.SIDE + (int) (x + half));
        }
        int cx = Math.clamp((int) ((x + wide) / City.CELL), 0, City.FAR - 1), cy = Math.clamp((int) ((wide - y) / City.CELL), 0, City.FAR - 1);
        return land.far().get(cy * City.FAR + cx);
    }

    /** How high something stands in a place, in one of the two times of the last picture. */
    double standing(double x, double y, int time) {
        return City.standing(view, land.ground(), land.shapes().cells(), land.shapes().forms(), time, (float) (x + City.SIDE / 2.0), (float) (City.SIDE / 2.0 - y));
    }

    static String gpu() {
        var device = TornadoExecutionPlan.getDevice(0, 0);
        return device.getPhysicalDevice().getDeviceName().strip() + ", " + device.getTornadoVMBackend().name();
    }

    @Override
    public void close() {
        try {
            plan.close();
        } catch (TornadoExecutionPlanException e) {
            throw new IllegalStateException(e);
        }
    }
}
