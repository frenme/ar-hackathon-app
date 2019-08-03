package culture.ar;

import java.util.List;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/feed")
public class FeedController {
    private final ObjectRepository repo;

    public FeedController(ObjectRepository repo) {
        this.repo = repo;
    }

    @GetMapping
    public List<CultureObject> feed(@RequestParam(defaultValue = "0") int page,
                                    @RequestParam(defaultValue = "10") int size) {
        return repo.feed(Math.max(page, 0), Math.min(Math.max(size, 1), 50));
    }
}
