package vehicleBooking.util;

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;

public class OtpMicroserviceClient {

    private static final String BASE_URL =
            "https://mustang-otp-service.vercel.app/api/otp";

    public static boolean createOtp(String userid, String userrole, String email) {
        return createOtp(userid, userrole, email, System.getenv("MUSTANG_OTP_API_KEY"));
    }

    public static boolean createOtp(String userid, String userrole, String email, String apiKey) {
        try {
            URL url = new URL(BASE_URL + "/create");
            HttpURLConnection con = (HttpURLConnection) url.openConnection();

            con.setRequestMethod("POST");
            con.setRequestProperty("Content-Type", "application/json");
            if (apiKey != null && !apiKey.trim().isEmpty()) {
                con.setRequestProperty("X-API-Key", apiKey.trim());
            }
            con.setDoOutput(true);

            String json = "{"
                    + "\"userid\":\"" + escapeJson(userid) + "\","
                    + "\"userrole\":\"" + escapeJson(userrole) + "\","
                    + "\"email\":\"" + escapeJson(email) + "\""
                    + "}";

            try (OutputStream os = con.getOutputStream()) {
                os.write(json.getBytes(StandardCharsets.UTF_8));
                os.flush();
            }

            if (con.getResponseCode() != HttpURLConnection.HTTP_OK) {
                return false;
            }

            try (BufferedReader br = new BufferedReader(
                    new InputStreamReader(con.getInputStream(), StandardCharsets.UTF_8))) {
                String response = br.readLine();
                return response != null && response.contains("\"success\":true");
            }

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public static boolean verifyOtp(String userid, String userrole, String otpCode) {
        return verifyOtp(userid, userrole, otpCode, System.getenv("MUSTANG_OTP_API_KEY"));
    }

    public static boolean verifyOtp(String userid, String userrole, String otpCode, String apiKey) {
        try {
            URL url = new URL(BASE_URL + "/verify");
            HttpURLConnection con = (HttpURLConnection) url.openConnection();

            con.setRequestMethod("POST");
            con.setRequestProperty("Content-Type", "application/json");
            if (apiKey != null && !apiKey.trim().isEmpty()) {
                con.setRequestProperty("X-API-Key", apiKey.trim());
            }
            con.setDoOutput(true);

            String json = "{"
                    + "\"userid\":\"" + escapeJson(userid) + "\","
                    + "\"userrole\":\"" + escapeJson(userrole) + "\","
                    + "\"otpCode\":\"" + escapeJson(otpCode) + "\""
                    + "}";

            try (OutputStream os = con.getOutputStream()) {
                os.write(json.getBytes(StandardCharsets.UTF_8));
                os.flush();
            }

            if (con.getResponseCode() != HttpURLConnection.HTTP_OK) {
                return false;
            }

            try (BufferedReader br = new BufferedReader(
                    new InputStreamReader(con.getInputStream(), StandardCharsets.UTF_8))) {
                String response = br.readLine();
                return response != null && response.contains("\"success\":true");
            }

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    private static String escapeJson(String value) {
        if (value == null) return "";
        return value.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}
