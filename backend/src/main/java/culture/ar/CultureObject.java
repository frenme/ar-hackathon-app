package culture.ar;

import com.fasterxml.jackson.annotation.JsonIgnore;

public class CultureObject {
    public final long id;
    public final String title;
    public final String description;
    public final double lat;
    public final double lon;
    public final Integer yearLost;
    public final String modelUrl;
    public final int likes;
    @JsonIgnore
    public final String modelFile;

    public CultureObject(long id, String title, String description, double lat, double lon, Integer yearLost, String modelFile, int likes) {
        this.id = id;
        this.title = title;
        this.description = description;
        this.lat = lat;
        this.lon = lon;
        this.yearLost = yearLost;
        this.modelFile = modelFile;
        this.modelUrl = modelFile == null ? null : "/api/objects/" + id + "/model";
        this.likes = likes;
    }
}
