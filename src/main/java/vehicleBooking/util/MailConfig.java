package vehicleBooking.util;

import jakarta.servlet.ServletContext;
import java.io.InputStream;
import java.util.Properties;

public class MailConfig {

    private static final String CONFIG_PATH = "/WEB-INF/mail.properties";

    private static Properties loadProperties(ServletContext context) {
        Properties props = new Properties();
        if (context != null) {
            try (InputStream in = context.getResourceAsStream(CONFIG_PATH)) {
                if (in != null) {
                    props.load(in);
                }
            } catch (Exception e) {
                System.err.println("Unable to load " + CONFIG_PATH + ": " + e.getMessage());
            }
        }
        return props;
    }

    public static String getFromEmail(ServletContext context) {
        String env = System.getenv("MUSTANG_MAIL_USERNAME");
        if (env != null && !env.trim().isEmpty()) {
            return env.trim();
        }
        Properties props = loadProperties(context);
        return props.getProperty("mail.username", "").trim();
    }

    public static String getAppPassword(ServletContext context) {
        String env = System.getenv("MUSTANG_MAIL_PASSWORD");
        if (env != null && !env.trim().isEmpty()) {
            return env.trim();
        }
        Properties props = loadProperties(context);
        return props.getProperty("mail.password", "").trim();
    }

    public static String getOtpApiKey(ServletContext context) {
        String env = System.getenv("MUSTANG_OTP_API_KEY");
        if (env != null && !env.trim().isEmpty()) {
            return env.trim();
        }
        Properties props = loadProperties(context);
        return props.getProperty("otp.api.key", "").trim();
    }
}
