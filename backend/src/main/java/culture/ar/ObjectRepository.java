package culture.ar;

import java.util.List;
import java.util.Optional;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

@Repository
public class ObjectRepository {
    private static final String COLUMNS = "id, title, description, lat, lon, year_lost, model_file, likes";

    private static final RowMapper<CultureObject> MAPPER = (rs, i) -> new CultureObject(
            rs.getLong("id"),
            rs.getString("title"),
            rs.getString("description"),
            rs.getDouble("lat"),
            rs.getDouble("lon"),
            (Integer) rs.getObject("year_lost"),
            rs.getString("model_file"),
            rs.getInt("likes"));

    private final JdbcTemplate jdbc;

    public ObjectRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public List<CultureObject> findAll() {
        return jdbc.query("select " + COLUMNS + " from objects order by id", MAPPER);
    }

    public Optional<CultureObject> findById(long id) {
        return jdbc.query("select " + COLUMNS + " from objects where id = ?", MAPPER, id).stream().findFirst();
    }

    public void setModel(long id, String file) {
        jdbc.update("update objects set model_file = ? where id = ?", file, id);
    }

    public void addLike(long id) {
        jdbc.update("update objects set likes = likes + 1 where id = ?", id);
    }

    public List<CultureObject> feed(int page, int size) {
        return jdbc.query("select " + COLUMNS + " from objects where model_file is not null order by likes desc, id limit ? offset ?", MAPPER, size, page * size);
    }
}
