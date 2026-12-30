package io.github.fredphoesh.decendantwidget;

import android.app.job.JobInfo;
import android.app.job.JobParameters;
import android.app.job.JobScheduler;
import android.app.job.JobService;
import android.content.ComponentName;
import android.content.Context;
import android.os.Build;
import android.os.PersistableBundle;

import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/** Asks the tablet: every 15 minutes (Android's shortest), after a tap, and while it heats. */
public class StatusJob extends JobService {
    static final String CHECK = "check", WAKE = "wake", SLEEP = "sleep";
    private static final String FOLLOW = "follow";
    private static final int REGULAR_ID = 1, NOW_ID = 2, FOLLOW_ID = 3;
    private static final long FOLLOW_MS = 9 * 60 * 1000;

    private final Map<Integer, Thread> running = new ConcurrentHashMap<>();

    static void keepChecking(Context context) {
        scheduler(context).schedule(job(context, REGULAR_ID, CHECK).setPeriodic(15 * 60 * 1000)
            .setRequiredNetworkType(JobInfo.NETWORK_TYPE_ANY).setPersisted(true).build());
    }

    static void stopChecking(Context context) { scheduler(context).cancelAll(); }

    static void now(Context context, String action) {
        if (!Tablet.linked(context))
            return;
        // No network condition: without one the tap must still end, as "No connection".
        if (Build.VERSION.SDK_INT >= 31
                && scheduler(context).schedule(job(context, NOW_ID, action).setExpedited(true).build())
                   == JobScheduler.RESULT_SUCCESS)
            return;
        scheduler(context).schedule(job(context, NOW_ID, action).setOverrideDeadline(0).build());
    }

    private static JobScheduler scheduler(Context context) { return context.getSystemService(JobScheduler.class); }

    private static JobInfo.Builder job(Context context, int id, String action) {
        PersistableBundle extras = new PersistableBundle();
        extras.putString("action", action);
        return new JobInfo.Builder(id, new ComponentName(context, StatusJob.class)).setExtras(extras);
    }

    @Override
    public boolean onStartJob(JobParameters params) {
        String action = params.getExtras().getString("action", CHECK);
        Thread thread = new Thread(() -> {
            try {
                run(action);
            } catch (InterruptedException e) {
                return;
            }
            running.remove(params.getJobId());
            jobFinished(params, false);
        });
        running.put(params.getJobId(), thread);
        thread.start();
        return true;
    }

    @Override
    public boolean onStopJob(JobParameters params) {
        Thread thread = running.remove(params.getJobId());
        if (thread != null)
            thread.interrupt();
        return false;
    }

    private void run(String action) throws InterruptedException {
        if (FOLLOW.equals(action)) {
            follow();
            return;
        }
        Tablet.Reply reply;
        if (CHECK.equals(action)) {
            reply = Tablet.status(this);
            if (reply.outcome == Tablet.Outcome.UNREACHABLE) {
                Thread.sleep(4000);
                reply = Tablet.status(this);
            }
        } else {
            boolean wake = WAKE.equals(action);
            reply = Tablet.power(this, wake);
            // The machine takes a moment to change; the picture waits for it.
            for (int i = 0; i < 15 && (i == 0 || reply.outcome == Tablet.Outcome.OK && reply.awake() != wake); i++) {
                if (reply.outcome != Tablet.Outcome.OK)
                    break;
                Thread.sleep(1000);
                reply = Tablet.status(this);
            }
        }
        PowerWidget.show(this, reply);
        if (heating(reply))
            scheduler(this).schedule(job(this, FOLLOW_ID, FOLLOW)
                .setRequiredNetworkType(JobInfo.NETWORK_TYPE_ANY).build());
    }

    private void follow() throws InterruptedException {
        long end = System.currentTimeMillis() + FOLLOW_MS;
        Tablet.Reply reply;
        do {
            Thread.sleep(10000);
            reply = Tablet.status(this);
            if (!PowerWidget.busy(this))
                PowerWidget.show(this, reply);
        } while (heating(reply) && System.currentTimeMillis() < end);
    }

    private static boolean heating(Tablet.Reply reply) {
        return reply.awake() && "Heating".equals(reply.body.optString("phase"));
    }
}
