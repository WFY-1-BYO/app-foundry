# RAW · T-103 回传（未验收）

> 收到：2026-12-05　来源：执行 AI 回传（经用户转贴）
> 核验结论：**不完整，退回**。文件在 `intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK); cont` 处截断；
> 缺 `lib/app_links.dart`、`test/tF22_app_links.dart`；缺 EVIDENCE（自述未运行验证）；缺 HANDOFF。
> 以下为原样存档，未做任何改动或补全。

---

按派发文件要求，先只回传 T-103，完成后停下等你回复「继续」再做 T-105。
说明：当前对话环境无法实际执行 dart / javac，所以 EVIDENCE 标记为未运行验证，不伪造编译/测试通过。

---

1. android/app/src/main/java/com/studyagent/app/LinkBridge.java

```java
package com.studyagent.app;

import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.net.Uri;
import android.webkit.JavascriptInterface;
import android.webkit.WebView;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.UUID;
import java.util.regex.Pattern;

/**
 * T-103 · 深链原生桥。
 *
 * JS: window.PlatformBridge.link
 * 方法同步返回 JSON 字符串：
 *   list()
 *   add(String payloadJson)
 *   remove(String id)
 *   open(String id)
 *
 * 存储：SharedPreferences("app_links") key = "app_links"
 * 值：AppLink 数组 JSON 字符串。
 */
public class LinkBridge {

    static final String PREFS = "app_links";
    static final String KEY = "app_links";

    private static final Pattern CUSTOM_SCHEME =
            Pattern.compile("^[A-Za-z][A-Za-z0-9+.\\-]*://");

    private static final String BUILTIN_JSON = "["
            + "{\"id\":\"bilibili\",\"label\":\"B 站\",\"uri\":\"bilibili://\",\"fallbackUrl\":\"https://www.bilibili.com\",\"builtin\":true},"
            + "{\"id\":\"workbuddy\",\"label\":\"WorkBuddy\",\"uri\":\"\",\"fallbackUrl\":\"\",\"builtin\":true},"
            + "{\"id\":\"maimemo\",\"label\":\"不背单词\",\"uri\":\"\",\"fallbackUrl\":\"\",\"builtin\":true}"
            + "]";

    private final Context context;

    @SuppressWarnings("unused")
    private final WebView webView;

    public LinkBridge(Context context, WebView webView) {
        this.context = context;
        this.webView = webView;
    }

    @JavascriptInterface
    public String list() {
        try {
            List<AppLink> links = loadLinks();
            StringBuilder sb = new StringBuilder();
            sb.append("{\"ok\":true,\"items\":");
            appendArray(sb, links);
            sb.append('}');
            return sb.toString();
        } catch (Exception e) {
            return err("NATIVE_ERROR");
        }
    }

    @JavascriptInterface
    public String add(String payloadJson) {
        try {
            JSONObject req = new JSONObject(payloadJson == null ? "{}" : payloadJson);
            String label = req.optString("label", "").trim();
            String uri = req.optString("uri", "");
            String fallbackUrl = req.optString("fallbackUrl", "");

            if (!validInput(label, uri, fallbackUrl)) {
                return err("INVALID_URI");
            }

            List<AppLink> links = loadLinks();
            String id = newId(links);
            AppLink link = new AppLink(id, label, uri, fallbackUrl, false);
            links.add(link);
            saveLinks(links);

            return "{\"ok\":true,\"item\":" + linkJson(link) + "}";
        } catch (Exception e) {
            return err("NATIVE_ERROR");
        }
    }

    @JavascriptInterface
    public String remove(String id) {
        try {
            List<AppLink> links = loadLinks();
            int index = indexOf(links, id);
            if (index < 0) {
                return err("NOT_FOUND");
            }

            AppLink link = links.get(index);
            if (link.builtin) {
                return err("BLOCKED");
            }

            links.remove(index);
            saveLinks(links);
            return "{\"ok\":true}";
        } catch (Exception e) {
            return err("NATIVE_ERROR");
        }
    }

    @JavascriptInterface
    public String open(String id) {
        try {
            List<AppLink> links = loadLinks();
            int index = indexOf(links, id);
            if (index < 0) {
                return err("NOT_FOUND");
            }

            AppLink link = links.get(index);

            // 1. uri
            if (link.uri != null && !link.uri.isEmpty() && isAllowedUri(link.uri)) {
                if (tryStartView(link.uri)) {
                    return "{\"ok\":true,\"used\":\"uri\"}";
                }
            }

            // 2. fallbackUrl
            if (link.fallbackUrl != null
                    && !link.fallbackUrl.isEmpty()
                    && isAllowedUri(link.fallbackUrl)) {
                if (tryStartView(link.fallbackUrl)) {
                    return "{\"ok\":true,\"used\":\"fallback\"}";
                }
            }

            // 3. share
            if (tryShare(link)) {
                return "{\"ok\":true,\"used\":\"share\"}";
            }

            return err("NO_HANDLER");
        } catch (Exception e) {
            return err("NATIVE_ERROR");
        }
    }

    // ------------------------------------------------------------ open helpers

    private boolean tryStartView(String url) {
        try {
            Intent intent = new Intent(Intent.ACTION_VIEW, Uri.parse(url));
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            cont
