package culture.ar;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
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
    public List<CultureObject> all() {
        return repo.findAll();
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
}
