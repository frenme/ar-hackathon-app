package culture.ar;

import java.util.List;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/objects")
public class ObjectController {
    private final ObjectRepository repo;

    public ObjectController(ObjectRepository repo) {
        this.repo = repo;
    }

    @GetMapping
    public List<CultureObject> all() {
        return repo.findAll();
    }

    @GetMapping("/{id}")
    public CultureObject one(@PathVariable long id) {
        return repo.findById(id).orElseThrow(NotFoundException::new);
    }
}
