package io.github.fredphoesh.decendantwidget;

import android.content.Context;
import android.content.SharedPreferences;

import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.regex.Pattern;

/**
 * Talks to Decendant on the tablet through its Remote Web Access link (remotewebroute.h).
 * GET /web/token answers 303 with an admission cookie; a request without a valid one gets no
 * answer at all, which Tailscale reports as 502. A replaced link answers 404.
 */
final class Tablet {
    enum Outcome { OK, SIGN_IN, BAD_LINK, UNREACHABLE }

    static final class Reply {
        final Outcome outcome;
        final JSONObject body;
        Reply(Outcome outcome, JSONObject body) { this.outcome = outcome; this.body = body; }
        boolean awake() { return body != null && body.optBoolean("connected") && body.optBoolean("awake"); }
    }

    private static final class Raw {
        int code;
        String body = "";
    }

    private static final String ADMISSION = "__Host-decenza_remote";
    private static final String SESSION = "decenza_session";
    private static final Pattern LINK =
        Pattern.compile("https://[a-z0-9-]+(\\.[a-z0-9-]+)*\\.ts\\.net/web/[A-Za-z0-9_-]{22}");
    private static final Pattern TEST_LINK =
        Pattern.compile("http://10\\.0\\.2\\.2:\\d+/web/[A-Za-z0-9_-]{22}");

    private Tablet() {}

    static SharedPreferences prefs(Context context) {
        return context.getSharedPreferences("tablet", Context.MODE_PRIVATE);
    }

    /** The link inside a scanned Phone Page code, or null when it is some other code. */
    static String linkFrom(String scanned) {
        if (scanned == null)
            return null;
        String link = scanned.trim();
        int query = link.indexOf('?');
        if (query >= 0)
            link = link.substring(0, query);
        boolean known = LINK.matcher(link).matches() || (BuildConfig.DEBUG && TEST_LINK.matcher(link).matches());
        return known ? link : null;
    }

    static boolean linked(Context context) {
        return !prefs(context).getString("link", "").isEmpty();
    }

    static void link(Context context, String link) {
        prefs(context).edit().clear().putString("link", link).apply();
    }

    static Reply status(Context context) { return request(context, "GET", "/api/power/status", null); }

    static Reply power(Context context, boolean wake) {
        return request(context, "POST", wake ? "/api/power/wake" : "/api/power/sleep", "{}");
    }

    static Reply signIn(Context context, String code) {
        try {
            return request(context, "POST", "/api/auth/login", new JSONObject().put("code", code).toString());
        } catch (org.json.JSONException e) {
            return new Reply(Outcome.UNREACHABLE, null);
        }
    }

    private static Reply request(Context context, String method, String path, String body) {
        String link = prefs(context).getString("link", "");
        if (link.isEmpty())
            return new Reply(Outcome.BAD_LINK, null);
        String origin = link.substring(0, link.indexOf("/web/"));
        Raw raw = null;
        if (!prefs(context).getString(ADMISSION, "").isEmpty())
            raw = send(context, method, origin + path, body);
        if (unanswered(raw)) {
            Raw entry = send(context, "GET", link, null);
            if (entry != null && entry.code == 404)
                return new Reply(Outcome.BAD_LINK, null);
            if (entry == null || entry.code != 303)
                return new Reply(Outcome.UNREACHABLE, null);
            raw = send(context, method, origin + path, body);
            if (unanswered(raw))
                return new Reply(Outcome.UNREACHABLE, null);
        }
        if (raw.code == 401)
            return new Reply(Outcome.SIGN_IN, null);
        if (raw.code / 100 != 2)
            return new Reply(Outcome.UNREACHABLE, null);
        try {
            return new Reply(Outcome.OK, new JSONObject(raw.body));
        } catch (org.json.JSONException e) {
            return new Reply(Outcome.UNREACHABLE, null);
        }
    }

    private static boolean unanswered(Raw raw) {
        return raw == null || raw.code == 502 || raw.code == 504;
    }

    private static Raw send(Context context, String method, String url, String body) {
        HttpURLConnection connection = null;
        try {
            connection = (HttpURLConnection) new URL(url).openConnection();
            connection.setInstanceFollowRedirects(false);
            connection.setConnectTimeout(10000);
            connection.setReadTimeout(10000);
            connection.setUseCaches(false);
            connection.setRequestMethod(method);
            connection.setRequestProperty("Cookie", ADMISSION + "=" + prefs(context).getString(ADMISSION, "")
                + "; " + SESSION + "=" + prefs(context).getString(SESSION, ""));
            if (body != null) {
                byte[] bytes = body.getBytes(StandardCharsets.UTF_8);
                connection.setDoOutput(true);
                connection.setFixedLengthStreamingMode(bytes.length);
                connection.setRequestProperty("Content-Type", "application/json");
                connection.getOutputStream().write(bytes);
            }
            Raw raw = new Raw();
            raw.code = connection.getResponseCode();
            keepCookies(context, connection.getHeaderFields().get("Set-Cookie"));
            InputStream in = raw.code >= 400 ? connection.getErrorStream() : connection.getInputStream();
            if (in != null) {
                ByteArrayOutputStream out = new ByteArrayOutputStream();
                byte[] buffer = new byte[4096];
                for (int n; (n = in.read(buffer)) > 0; )
                    out.write(buffer, 0, n);
                raw.body = out.toString("UTF-8");
            }
            return raw;
        } catch (IOException e) {
            return null;
        } finally {
            if (connection != null)
                connection.disconnect();
        }
    }

    private static void keepCookies(Context context, List<String> cookies) {
        if (cookies == null)
            return;
        for (String cookie : cookies)
            for (String name : new String[] {ADMISSION, SESSION})
                if (cookie.startsWith(name + "="))
                    prefs(context).edit().putString(name, cookie.substring(name.length() + 1).split(";", 2)[0]).commit();
    }
}
