package runners;

import com.intuit.karate.junit5.Karate;

class RestfulBookerRunner {
    @Karate.Test
    Karate testRestfulBooker() {
        return Karate.run("classpath:features/RestfulBooker.feature").relativeTo(getClass());
    }
}
