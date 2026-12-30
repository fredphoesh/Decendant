package io.github.fredphoesh.decendantwidget;

import android.app.PendingIntent;
import android.appwidget.AppWidgetManager;
import android.appwidget.AppWidgetProvider;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.widget.RemoteViews;

import org.json.JSONObject;

/** The mug: green line when the machine is on, red X when it is off, grey when unknown. */
public class PowerWidget extends AppWidgetProvider {
    static final String ON = "on", OFF = "off", UNKNOWN = "unknown", SET_UP = "setup";
    private static final String TAP = "io.github.fredphoesh.decendantwidget.TAP";
    private static final long BUSY_MS = 40000;

    @Override
    public void onUpdate(Context context, AppWidgetManager manager, int[] ids) {
        draw(context);
        StatusJob.keepChecking(context);
        StatusJob.now(context, StatusJob.CHECK);
    }

    @Override
    public void onDisabled(Context context) { StatusJob.stopChecking(context); }

    @Override
    public void onReceive(Context context, Intent intent) {
        super.onReceive(context, intent);
        if (!TAP.equals(intent.getAction()) || busy(context))
            return;
        String state = state(context);
        String action = ON.equals(state) ? StatusJob.SLEEP : OFF.equals(state) ? StatusJob.WAKE : StatusJob.CHECK;
        Tablet.prefs(context).edit()
            .putLong("busySince", System.currentTimeMillis())
            .putString("caption", ON.equals(state) ? "Turning off…" : OFF.equals(state) ? "Turning on…" : "Checking…")
            .commit();
        draw(context);
        StatusJob.now(context, action);
    }

    static String state(Context context) {
        return Tablet.linked(context) ? Tablet.prefs(context).getString("state", UNKNOWN) : SET_UP;
    }

    static String caption(Context context) {
        return Tablet.linked(context) ? Tablet.prefs(context).getString("caption", "Checking…") : "Tap to set up";
    }

    static boolean busy(Context context) {
        return System.currentTimeMillis() - Tablet.prefs(context).getLong("busySince", 0) < BUSY_MS;
    }

    static int picture(Context context) {
        String state = state(context);
        return ON.equals(state) ? R.drawable.mug_on : OFF.equals(state) ? R.drawable.mug_off : R.drawable.mug_unknown;
    }

    /** Stores what the tablet answered and redraws. */
    static void show(Context context, Tablet.Reply reply) {
        String state = UNKNOWN, caption;
        switch (reply.outcome) {
            case OK:
                boolean connected = reply.body.optBoolean("connected");
                state = !connected ? UNKNOWN : reply.awake() ? ON : OFF;
                caption = words(reply.body, connected, reply.awake());
                break;
            case SIGN_IN: state = SET_UP; caption = "Enter code"; break;
            case BAD_LINK: state = SET_UP; caption = "Scan again"; break;
            default: caption = "No connection";
        }
        Tablet.prefs(context).edit().putString("state", state).putString("caption", caption)
            .remove("busySince").commit();
        draw(context);
    }

    private static String words(JSONObject status, boolean connected, boolean awake) {
        if (!connected)
            return "DE1 offline";
        if (!awake)
            return "Asleep";
        String phase = status.optString("phase");
        long temperature = Math.round(status.optDouble("temperature", 0));
        if ("Heating".equals(phase))
            return temperature > 0 ? "Heating " + temperature + "°C" : "Heating";
        return "Ready".equals(phase) ? "Ready" : "Refill".equals(phase) ? "Needs water" : "On";
    }

    static void draw(Context context) {
        RemoteViews views = new RemoteViews(context.getPackageName(), R.layout.power_widget);
        views.setImageViewResource(R.id.mug, picture(context));
        views.setTextViewText(R.id.caption, caption(context));
        views.setContentDescription(R.id.mug, "Decendant, " + caption(context));
        int flags = PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE;
        views.setOnClickPendingIntent(R.id.root, SET_UP.equals(state(context))
            ? PendingIntent.getActivity(context, 0, new Intent(context, MainActivity.class), flags)
            : PendingIntent.getBroadcast(context, 0, new Intent(context, PowerWidget.class).setAction(TAP), flags));
        AppWidgetManager.getInstance(context).updateAppWidget(new ComponentName(context, PowerWidget.class), views);
    }
}
