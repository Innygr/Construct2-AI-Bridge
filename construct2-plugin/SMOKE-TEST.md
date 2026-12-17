# Construct 2 AI Bridge — manual SDK smoke test

This checklist covers the part automated CI cannot prove: loading the plugin in the actual Construct 2 editor and using it from a preview. Run it on a disposable test project first. The plugin is a development-time companion, not a runtime dependency for shipped games.

## 1. Prepare the environment

1. Start the bridge on the same computer as Construct 2:
   `construct2-ai-bridge`
2. Confirm the local service responds:
   `curl -fsS http://127.0.0.1:8765/api/status`
3. Keep the service bound to loopback. Do not use a LAN address or expose it through a public tunnel.
4. In Firefox, load the `browser-extension` folder temporarily from `about:debugging#/runtime/this-firefox`. Sign in normally to ChatGPT or Claude.
5. Use a disposable `.capx` / `.caproj` project. Make a separate copy before testing any project-write features.

## 2. Install and discover the Construct 2 plugin

For Construct 2 running under Wine, close the editor and run `./install-wine.sh` from this directory. If the editor uses a non-default prefix, set `WINEPREFIX`; if multiple Wine users contain Construct 2 data, set `WINE_USER`.

1. Confirm the installer reports the expected `AppData/Roaming/Construct2/plugins/AI_Bridge` destination.
2. Confirm the installed folder contains `edittime.js`, `runtime.js`, `common.js`, and `PluginIcon.ico`.
3. Reopen Construct 2.
4. Create/open the disposable project, choose **Insert new object**, and locate **AI Bridge** in the **Web** category.
5. Insert one AI Bridge object. It is single-global and does not need to be placed on a layout.
6. Save, close, and reopen the project. Confirm the object remains available and the editor does not report a plugin-loading error.

## 3. Verify the companion connection and project context

1. Add an event that calls **Connect** on start.
2. Confirm **On connected** fires and **Is connected** evaluates true.
3. Call **Open project** with a Linux path readable by the bridge process (for Wine, use the host path, not a `C:\\` path).
4. Confirm **On project opened** fires and `ProjectSHA256` is a 64-character hash.
5. Call **Get AI context**.
6. Confirm **On context ready** fires and `ProjectContext` contains the project summary.
7. Try a non-loopback base URL with **Set base URL**. Confirm it is rejected and **On error** fires.

## 4. Verify the browser-AI round trip (no API key)

1. Keep the Firefox extension popup open on a signed-in ChatGPT tab.
2. In Construct 2, call **Send to Browser AI** with provider **ChatGPT**, a unique prompt, and a unique tag. Optionally include project context.
3. Confirm **On request complete** means only that the request was queued; it is not the final AI response.
4. In the extension popup, confirm the request appears in **Construct 2 request inbox**.
5. Select **Load into active AI tab**. Confirm the prompt is inserted but not submitted automatically.
6. Review and submit the prompt yourself on the AI website. Wait until the answer is complete.
7. Return to the extension popup on that same AI tab and select **Return visible AI reply to Construct 2**.
8. Confirm **On AI response** fires with the matching tag. Read the returned text with `AIResponse` or `Response`.
9. Repeat with Claude. If testing **Any connected AI**, have more than one provider tab available and verify the selected provider matches the returned request metadata.

## 5. Verify cancellation and errors

1. Start another browser-AI request and record `RequestID`.
2. Call **Disconnect** before returning the AI reply.
3. Confirm **On disconnected** fires and no later **On AI response** is raised for the cancelled request.
4. Query the local request status:
   `curl -fsS http://127.0.0.1:8765/api/ai/requests/REQUEST_ID`
   The request should report `cancelled`.
5. Reconnect and repeat using **Cancel requests**. Confirm it also cancels pending browser-AI work.
6. Stop the bridge and call **Connect**. Confirm **On error** fires; restart the bridge and confirm connection succeeds again.

## 6. Optional local Ollama test

1. Start Ollama and install a model separately.
2. Call **Check Ollama**. Confirm **On Ollama status** fires and `OllamaModels` contains the installed model list.
3. Call **Chat with Ollama** using a short prompt and an installed model.
4. Confirm **Response** contains the result and **SelectedModel** reports the model used.

## 7. Record the result

Record the following separately; do not treat CI success as a substitute for these editor checks:

- Construct 2 editor version and Wine version (if applicable).
- Operating system and browser used for the extension.
- Whether the plugin appeared under **Web** and survived a project reopen.
- Whether connection, project context, ChatGPT, Claude, cancellation, and optional Ollama tests passed.
- Any exact Construct 2 error text or browser-console error.

## Expected limitations

- The extension popup must remain open while it polls for queued work.
- The user must submit prompts on ChatGPT / Claude and explicitly return the visible response.
- Browser selectors can break when provider websites change.
- The plugin does not translate Wine paths automatically.
- The browser relay does not edit project files. XML changes remain in the separate review-and-approve bridge workflow.
- Do not mark B1 as fully verified until the plugin has been loaded and exercised in the real Construct 2 editor and preview.
