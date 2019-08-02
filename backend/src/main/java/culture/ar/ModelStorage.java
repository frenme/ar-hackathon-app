package culture.ar;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.Resource;
import org.springframework.core.io.support.PathMatchingResourcePatternResolver;
import org.springframework.stereotype.Component;

@Component
public class ModelStorage {
    private final Path dir;

    public ModelStorage(@Value("${models.dir}") String dir) throws IOException {
        this.dir = Paths.get(dir);
        Files.createDirectories(this.dir);
        Resource[] seeds = new PathMatchingResourcePatternResolver().getResources("classpath:models/*.obj");
        for (Resource seed : seeds) {
            Path target = this.dir.resolve(seed.getFilename());
            if (!Files.exists(target)) {
                try (InputStream in = seed.getInputStream()) {
                    Files.copy(in, target);
                }
            }
        }
    }

    public Path path(String name) {
        return dir.resolve(name).normalize();
    }

    public void save(String name, InputStream in) throws IOException {
        Files.copy(in, path(name), StandardCopyOption.REPLACE_EXISTING);
    }
}
