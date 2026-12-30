package io.github.fredphoesh.decendantwidget;

import android.app.Activity;
import android.appwidget.AppWidgetManager;
import android.content.ComponentName;
import android.content.Intent;
import android.content.SharedPreferences;
import android.graphics.Color;
import android.graphics.drawable.GradientDrawable;
import android.os.Bundle;
import android.text.InputType;
import android.view.Gravity;
import android.view.View;
import android.widget.Button;
import android.widget.EditText;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;

import com.google.zxing.integration.android.IntentIntegrator;
import com.google.zxing.integration.android.IntentResult;

/** Set-up: scan the Phone Page code, then add the widget. */
public class MainActivity extends Activity implements SharedPreferences.OnSharedPreferenceChangeListener {
    private ImageView mug;
    private TextView title, help;
    private EditText code;
    private Button main, rescan;

    @Override
    protected void onCreate(Bundle saved) {
        super.onCreate(saved);
        LinearLayout column = new LinearLayout(this);
        column.setOrientation(LinearLayout.VERTICAL);
        column.setGravity(Gravity.CENTER);
        column.setPadding(dp(28), dp(56), dp(28), dp(56));
        mug = new ImageView(this);
        column.addView(mug, new LinearLayout.LayoutParams(dp(150), dp(150)));
        title = text(column, 26, Color.WHITE);
        help = text(column, 18, 0xffc4c4d6);
        code = new EditText(this);
        code.setInputType(InputType.TYPE_CLASS_NUMBER);
        code.setHint("6-digit code");
        code.setGravity(Gravity.CENTER);
        code.setTextSize(24);
        column.addView(code, new LinearLayout.LayoutParams(dp(200), LinearLayout.LayoutParams.WRAP_CONTENT));
        main = button(column, 0xff4d86f7);
        rescan = button(column, 0xff33334d);
        rescan.setText("Scan again");
        rescan.setOnClickListener(v -> scan());
        ScrollView scroll = new ScrollView(this);
        scroll.setFillViewport(true);
        scroll.addView(column);
        setContentView(scroll);
        accept(getIntent());
    }

    @Override
    protected void onNewIntent(Intent intent) {
        super.onNewIntent(intent);
        accept(intent);
    }

    // The emulator has no camera to show a code to.
    private void accept(Intent intent) {
        if (BuildConfig.DEBUG && intent.hasExtra("link"))
            scanned(intent.getStringExtra("link"));
    }

    @Override
    protected void onResume() {
        super.onResume();
        Tablet.prefs(this).registerOnSharedPreferenceChangeListener(this);
        refresh(null);
        StatusJob.now(this, StatusJob.CHECK);
    }

    @Override
    protected void onPause() {
        Tablet.prefs(this).unregisterOnSharedPreferenceChangeListener(this);
        super.onPause();
    }

    @Override
    public void onSharedPreferenceChanged(SharedPreferences prefs, String key) {
        runOnUiThread(() -> refresh(null));
    }

    private boolean added() {
        return AppWidgetManager.getInstance(this)
            .getAppWidgetIds(new ComponentName(this, PowerWidget.class)).length > 0;
    }

    private void refresh(String problem) {
        boolean linked = Tablet.linked(this);
        String caption = PowerWidget.caption(this);
        boolean needsCode = linked && "Enter code".equals(caption);
        boolean needsScan = !linked || "Scan again".equals(caption);
        mug.setImageResource(PowerWidget.picture(this));
        code.setVisibility(needsCode ? View.VISIBLE : View.GONE);
        rescan.setVisibility(needsScan ? View.GONE : View.VISIBLE);
        title.setText(needsScan ? "Connect to your tablet" : needsCode ? "Sign in" : caption);
        String words;
        if (needsScan) {
            words = "On the tablet, open Decendant and go to Settings > Connections. Then scan the Phone Page code.";
            main.setText("Scan the code");
            main.setOnClickListener(v -> scan());
        } else if (needsCode) {
            words = "Type the code from your authenticator app.";
            main.setText("Sign in");
            main.setOnClickListener(v -> signIn());
        } else if (added()) {
            words = "The widget is on your Home screen. Tap it to turn the machine on or off.";
            main.setText("Check now");
            main.setOnClickListener(v -> StatusJob.now(this, StatusJob.CHECK));
        } else {
            words = "Connected to your tablet. Now add the widget to your Home screen.";
            main.setText("Add the widget");
            main.setOnClickListener(v -> addWidget());
            if ("Offline".equals(caption))
                words = "Check that Decendant is open on the tablet and that Tailscale says Active.";
        }
        help.setText(problem != null ? problem : words);
        help.setTextColor(problem != null ? 0xffffb000 : 0xffc4c4d6);
    }

    private void addWidget() {
        AppWidgetManager manager = AppWidgetManager.getInstance(this);
        if (!manager.isRequestPinAppWidgetSupported()
                || !manager.requestPinAppWidget(new ComponentName(this, PowerWidget.class), null, null))
            refresh("Press and hold an empty part of the Home screen, tap Widgets, then choose Decendant Widget.");
    }

    private void scan() {
        new IntentIntegrator(this).setCaptureActivity(ScanActivity.class).setDesiredBarcodeFormats(IntentIntegrator.QR_CODE)
            .setPrompt("Point at the Phone Page code").setBeepEnabled(false).setOrientationLocked(false).initiateScan();
    }

    @Override
    protected void onActivityResult(int request, int result, Intent data) {
        IntentResult scan = IntentIntegrator.parseActivityResult(request, result, data);
        if (scan == null)
            super.onActivityResult(request, result, data);
        else if (scan.getContents() != null)
            scanned(scan.getContents());
    }

    private void scanned(String contents) {
        String link = Tablet.linkFrom(contents);
        if (link == null) {
            // After onResume, which would overwrite it.
            main.post(() -> refresh(contents.contains("login.tailscale.com")
                ? "That was the Tailscale sign-in code. Scan the one beside Phone Page."
                : "That code will not work. The text beside the Phone Page code must say \"Scan, then install it as an app\"."));
            return;
        }
        Tablet.link(this, link);
        PowerWidget.draw(this);
        StatusJob.now(this, StatusJob.CHECK);
    }

    private void signIn() {
        String typed = code.getText().toString().trim();
        main.setEnabled(false);
        new Thread(() -> {
            Tablet.Reply reply = Tablet.signIn(this, typed);
            boolean in = reply.outcome == Tablet.Outcome.OK && reply.body.optBoolean("success");
            if (in)
                PowerWidget.show(this, Tablet.status(this));
            runOnUiThread(() -> {
                main.setEnabled(true);
                code.setText("");
                refresh(in ? null : "That code was not accepted. Please try the next one.");
            });
        }).start();
    }

    private TextView text(LinearLayout column, int size, int color) {
        TextView view = new TextView(this);
        view.setTextSize(size);
        view.setTextColor(color);
        view.setGravity(Gravity.CENTER);
        view.setPadding(0, dp(18), 0, 0);
        column.addView(view);
        return view;
    }

    private Button button(LinearLayout column, int color) {
        Button view = new Button(this);
        view.setAllCaps(false);
        view.setTextSize(20);
        view.setTextColor(Color.WHITE);
        GradientDrawable shape = new GradientDrawable();
        shape.setColor(color);
        shape.setCornerRadius(dp(18));
        view.setBackground(shape);
        LinearLayout.LayoutParams params = new LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, dp(60));
        params.topMargin = dp(20);
        column.addView(view, params);
        return view;
    }

    private int dp(int value) { return Math.round(value * getResources().getDisplayMetrics().density); }
}
