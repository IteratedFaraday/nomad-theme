// NOMAD Constellation layout: 36px top bar, floating 58px dock, orbital wallpaper and
// the instruments card. Replaces the existing panels (install.py backs them up first).
const HOME = "@HOME@";
const LAUNCHERS = @LAUNCHERS@;
locked = false;
// Old panels go only after the new ones are built, so a failure never leaves the screen bare.
const old = panels();

function add(panel, type, groups) {
  const w = panel.addWidget(type);
  for (const group in groups || {}) {
    w.currentConfigGroup = group.split("/");
    for (const key in groups[group]) w.writeConfig(key, groups[group][key]);
  }
  return w;
}

const top = new Panel;
top.location = "top"; top.height = 36; top.lengthMode = "fill"; top.alignment = "left"; top.offset = 0;
top.floating = false; top.hiding = "none"; top.opacity = "translucent";
add(top, "org.faraday.nomad.wordmark");
add(top, "org.kde.plasma.appmenu");
add(top, "org.kde.plasma.panelspacer", {General: {expanding: true}});
add(top, "org.kde.plasma.pager");
add(top, "org.kde.plasma.marginsseparator");
add(top, "org.kde.plasma.systemtray");
add(top, "org.kde.plasma.showdesktop");
add(top, "org.kde.plasma.digitalclock", {Appearance: {
  autoFontAndSize: false, customDateFormat: "ddd  dd MMM", dateDisplayFormat: 1, dateFormat: "custom",
  fontFamily: "Inter", fontSize: 7, fontWeight: 500, showDate: true, showSeconds: 0, use24hFormat: 2}});

const dock = new Panel;
dock.location = "bottom"; dock.height = 58; dock.floating = true; dock.opacity = "translucent";
dock.hiding = "dodgewindows"; dock.alignment = "center"; dock.offset = 0;
dock.minimumLength = 320; dock.maximumLength = Math.floor(screenGeometry(dock.screen).width * .88);
dock.lengthMode = "fit";
add(dock, "org.kde.plasma.kickoff", {General: {
  icon: HOME + "/.local/share/icons/hicolor/scalable/apps/nomad-constellation-launcher.svg", menuLabel: ""}});
add(dock, "org.kde.plasma.icontasks", {General: {launchers: LAUNCHERS, iconSpacing: 1}});

const wallpaper = "file://" + HOME + "/.local/share/wallpapers/NomadConstellationSharp.png";
for (const d of desktops()) {
  d.wallpaperPlugin = "org.kde.image";
  d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
  d.writeConfig("Image", wallpaper);
  d.writeConfig("FillMode", 2);
}
const main = desktops().find(d => d.screen === top.screen) || desktops()[0];
if (main && main.widgets("org.faraday.orbital.instruments").length === 0)
  main.addWidget("org.faraday.orbital.instruments", 304, 192, 352, 464);

for (const p of old) p.remove();

print(JSON.stringify({top: top.widgets().map(w => w.type), dock: dock.widgets().map(w => w.type),
                      screen: top.screen, desktops: desktops().length}));
