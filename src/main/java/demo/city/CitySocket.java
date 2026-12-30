package demo.city;

import io.quarkus.websockets.next.OnTextMessage;
import io.quarkus.websockets.next.WebSocket;
import io.quarkus.websockets.next.WebSocketConnection;
import io.vertx.core.buffer.Buffer;
import jakarta.inject.Inject;
import jakarta.inject.Singleton;
import java.util.List;
import org.jboss.logging.Logger;
import tools.jackson.databind.ObjectMapper;

/** The page asks for one picture after the other, and says what the visitor did. */
@Singleton
@WebSocket(path = "/city")
public class CitySocket {

    private static final Logger LOG = Logger.getLogger("City");

    /** @param doing while it starts @param film the chapters, when the page says hello */
    public record News(boolean ready, String doing, Show.State state, List<Part> film) {
    }

    public record Part(String id, double from, double takes, boolean extra) {
    }

    @Inject
    Show show;
    @Inject
    ObjectMapper json;

    @OnTextMessage
    void asked(String text, WebSocketConnection from) throws Exception {
        if (!show.ready()) {
            send(from, new News(false, show.doing(), null, null), null);
            return;
        }
        var wish = json.readValue(text, Show.Wish.class);
        var frame = show.frame(wish);
        var film = wish.hello() == null ? null : show.film().chapters().stream().map(c -> new Part(c.id(), c.from(), c.takes(), c.extra())).toList();
        send(from, new News(true, null, frame.state(), film), frame.picture());
    }

    private void send(WebSocketConnection to, News news, byte[] picture) {
        try { // one after the other, or two pictures get mixed up on their way
            if (to.isOpen()) {
                to.sendTextAndAwait(json.writeValueAsString(news));
                if (picture != null) {
                    to.sendBinaryAndAwait(Buffer.buffer(picture));
                }
            }
        } catch (RuntimeException e) {
            LOG.debug("Nobody is there", e); // the page left just now
        }
    }
}
