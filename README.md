# Relay
Install Node.js 22 or newer. In Terminal on your Mac, open the extracted folder and run

    node server.mjs

Open the printed localhost link in Chrome. Send the pairing link shown on that page privately to your phone and open it on the same trusted Wi-Fi. If several appear choose your Wi-Fi address. Allow incoming connections on your private network. Tap Demo on the laptop and check the phone, then Clear.

For live use press Ctrl+C in Terminal. In macOS zsh run

    read -rs "OPENAI_API_KEY?OpenAI API key: "
    export OPENAI_API_KEY
    node server.mjs

Use the new links after each restart. API usage is billed separately. STT_MODEL and CHAT_MODEL environment variables override the defaults in server.mjs.

Get participant permission before capture. Open your meeting in another Chrome tab, click Share meeting tab in Relay, select that meeting tab and enable Share tab audio. Chrome requests video too. Relay only processes audio. Leave Relay open and keep the phone awake. Try asking a question yourself with the other side muted, then ask the remote participant to ask one. Headphones reduce echo. Remote echo, shared media or mic monitoring can still trigger responses. All remote speakers are treated alike. Background tab throttling, quiet speech and long sentences may delay or interrupt detection. Clips split after pauses or 20 seconds.

Audio clips go to OpenAI for transcription and recent transcript context goes to OpenAI for answers. Relay keeps ten cards and five transcript segments in server memory. Local network traffic uses unencrypted HTTP. Anyone with the viewer link can read cards. Avoid sensitive calls and public networks. Stop capture, Clear, then Ctrl+C to invalidate links. Close viewer tabs and run unset OPENAI_API_KEY when finished.
