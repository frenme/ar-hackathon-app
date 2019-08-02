package culture.ar;

import static org.junit.Assert.assertEquals;

import org.junit.Test;

public class GeoTest {
    @Test
    public void samePointIsZero() {
        assertEquals(0, Geo.distance(55.75, 37.61, 55.75, 37.61), 0.001);
    }

    @Test
    public void oneDegreeOfLatitude() {
        assertEquals(111195, Geo.distance(0, 0, 1, 0), 1);
    }

    @Test
    public void distanceIsSymmetric() {
        double a = Geo.distance(55.77226, 37.63651, 55.75654, 37.62148);
        double b = Geo.distance(55.75654, 37.62148, 55.77226, 37.63651);
        assertEquals(a, b, 0.001);
    }
}
