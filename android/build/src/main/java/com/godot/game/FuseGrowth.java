package com.godot.game;

import android.app.Activity;
import android.content.ClipData;
import android.content.Intent;
import android.net.Uri;
import android.os.RemoteException;
import android.view.View;
import androidx.core.content.FileProvider;
import com.android.installreferrer.api.InstallReferrerClient;
import com.android.installreferrer.api.InstallReferrerStateListener;
import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.UsedByGodot;
import java.io.File;
import java.io.FileOutputStream;
import java.util.concurrent.atomic.AtomicReference;

public final class FuseGrowth extends GodotPlugin {
    private static final AtomicReference<String> link = new AtomicReference<>("");
    private final AtomicReference<String> referral = new AtomicReference<>("");
    private InstallReferrerClient client;
    public FuseGrowth(Godot godot) { super(godot); }
    @Override public String getPluginName() { return "FuseGrowth"; }

    static void receive(Intent intent) {
        if (intent == null || !Intent.ACTION_VIEW.equals(intent.getAction())) return;
        Uri uri = intent.getData();
        if (uri != null && "fuseblock".equals(uri.getScheme()) &&
                "challenge".equals(uri.getHost()) && uri.toString().length() <= 512) {
            link.set(uri.toString());
        }
    }

    @UsedByGodot public String takeLink() { return link.getAndSet(""); }
    @UsedByGodot public String takeReferral() { return referral.getAndSet(""); }
    @UsedByGodot public void fetchReferral() {
        Activity a = getActivity();
        if (a == null) return;
        a.runOnUiThread(() -> {
            if (client != null) return;
            try {
                client = InstallReferrerClient.newBuilder(a).build();
                client.startConnection(new InstallReferrerStateListener() {
                    public void onInstallReferrerSetupFinished(int status) {
                        try {
                            if (client != null && status == InstallReferrerClient.InstallReferrerResponse.OK) {
                                String raw = client.getInstallReferrer().getInstallReferrer();
                                referral.set(raw == null || raw.isEmpty() || raw.length()>2048 ? "organic" : raw);
                            }
                        } catch (RemoteException | RuntimeException ignored) {
                            // Leave unresolved so next launch can retry.
                        } finally { close(); }
                    }
                    public void onInstallReferrerServiceDisconnected() { close(); }
                });
            } catch (RuntimeException ignored) { close(); }
        });
    }
    private void close() {
        InstallReferrerClient active = client;
        client = null;
        if (active != null) active.endConnection();
    }
    @Override public void onMainDestroy() { close(); }

    @UsedByGodot public boolean shareCard(byte[] png, String text) {
        Activity a = getActivity();
        if (a == null || a.isFinishing()) return false;
        try {
            Intent send = new Intent(Intent.ACTION_SEND).putExtra(Intent.EXTRA_TEXT,text);
            send.setType("text/plain");
            if (png.length > 0) {
                File dir = new File(a.getCacheDir(),"scorecards");
                dir.mkdirs();
                File[] stale = dir.listFiles();
                if (stale != null) for (File f : stale)
                    if (f.lastModified() < System.currentTimeMillis()-86400000L) f.delete();
                File card = File.createTempFile("FuseBlock-", ".png",dir);
                try (FileOutputStream out = new FileOutputStream(card)) { out.write(png); }
                Uri uri = FileProvider.getUriForFile(a,a.getPackageName()+".cards",card);
                send.setType("image/png").putExtra(Intent.EXTRA_STREAM,uri);
                send.setClipData(ClipData.newRawUri("FuseBlock",uri));
                send.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
            }
            a.startActivity(Intent.createChooser(send,"Share FuseBlock"));
            return true;
        } catch (Exception e) { return false; }
    }
}
