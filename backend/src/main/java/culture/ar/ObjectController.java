package culture.ar;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Comparator;
import java.util.List;
import java.util.stream.Collectors;
import org.springframework.core.io.FileSystemResource;
import org.springframework.core.io.Resource;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

@RestController
@RequestMapping("/api/objects")
public class ObjectController {
    private final ObjectRepository repo;
    private final ModelStorage storage;

    public ObjectController(ObjectRepository repo, ModelStorage storage) {
        this.repo = repo;
        this.storage = storage;
    }

    @GetMapping
    public List<CultureObject> all(@RequestParam(required = false) Double lat,
                                   @RequestParam(required = false) Double lon,
                                   @RequestParam(defaultValue = "5000") double radius) {
        List<CultureObject> all = repo.findAll();
        if (lat == null || lon == null) {
            return all;
        }
        return all.stream()
                .filter(o -> Geo.distance(lat, lon, o.lat, o.lon) <= radius)
                .sorted(Comparator.comparingDouble(o -> Geo.distance(lat, lon, o.lat, o.lon)))
                .collect(Collectors.toList());
    }

    @GetMapping("/{id}")
    public CultureObject one(@PathVariable long id) {
        return repo.findById(id).orElseThrow(NotFoundException::new);
    }

    @GetMapping("/{id}/model")
    public ResponseEntity<Resource> model(@PathVariable long id) {
        CultureObject object = repo.findById(id).orElseThrow(NotFoundException::new);
        if (object.modelFile == null) {
            throw new NotFoundException();
        }
        Path path = storage.path(object.modelFile);
        if (!Files.exists(path)) {
            throw new NotFoundException();
        }
        return ResponseEntity.ok().contentType(MediaType.APPLICATION_OCTET_STREAM).body(new FileSystemResource(path));
    }

    @PostMapping("/{id}/model")
    public CultureObject upload(@PathVariable long id, @RequestParam("file") MultipartFile file) throws IOException {
        repo.findById(id).orElseThrow(NotFoundException::new);
        String name = "object-" + id + ".obj";
        storage.save(name, file.getInputStream());
        repo.setModel(id, name);
        return repo.findById(id).orElseThrow(NotFoundException::new);
    }

    @PostMapping("/{id}/like")
    public CultureObject like(@PathVariable long id) {
        repo.findById(id).orElseThrow(NotFoundException::new);
        repo.addLike(id);
        return repo.findById(id).orElseThrow(NotFoundException::new);
    }
}
