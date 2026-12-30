package demo.city;

import java.io.ByteArrayInputStream;
import java.io.InputStream;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import togo.web.Resources;

/** Fetches the maps and heights from the site, several at once, while Java already reads the first ones. */
final class Download {

    private static final int AT_ONCE = 6;
    private static final Map<String, CompletableFuture<byte[]>> FILES = new HashMap<>();
    private static long came; // bytes

    private Download() {
    }

    static void start(List<String> names) {
        ExecutorService lines = Executors.newFixedThreadPool(AT_ONCE);
        for (String name : names) {
            var file = new CompletableFuture<byte[]>();
            FILES.put(name, file);
            lines.submit(() -> {
                try {
                    var before = new long[1];
                    byte[] bytes = Resources.fetchNamed("data/" + name, sum -> {
                        came += sum - before[0];
                        before[0] = sum;
                    });
                    if (bytes == null) {
                        throw new IllegalStateException(name + " is missing");
                    }
                    file.complete(bytes);
                } catch (Throwable e) {
                    file.completeExceptionally(e);
                }
            });
        }
        lines.shutdown();
    }

    /** Waits for a file. What was packed with gzip is unpacked. Each file is given only once, unless nobody asked for it before. */
    static InputStream get(String name) {
        var file = FILES.remove(name);
        byte[] bytes = file == null ? Resources.fetchNamed("data/" + name, sum -> { }) : file.join();
        return new ByteArrayInputStream(bytes);
    }

    static String progress() {
        return came == 0 ? "" : ", " + came / 1_000_000 + " MB have come";
    }
}
