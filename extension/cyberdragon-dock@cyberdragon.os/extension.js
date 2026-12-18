import St from 'gi://St';
import Clutter from 'gi://Clutter';
import Gio from 'gi://Gio';
import GLib from 'gi://GLib';
import Shell from 'gi://Shell';
import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';

const ICON_DIR = '/home/zyr/Pictures/CyberDragon/icons';

const CATEGORIES = [
    {label: 'Cyber Destruction', icon: 'cybersecurity.png', tokens: ['x-pentest']},
    {label: 'Cyber Eksploring',  icon: 'network.png',       tokens: ['network']},
    {label: 'Cyber Fusion',      icon: 'applications.png',  tokens: ['office']},
    {label: 'Cyber RevySystem',  icon: 'system.png',        tokens: ['system', 'settings']},
    {label: 'Cyber Repair',      icon: 'utilities.png',     tokens: ['utility', 'accessories']},
];

const PINNED = ['com.anthropic.Claude.desktop', 'org.gnome.Nautilus.desktop'];

const ICON_SIZE = 40;
const MAX_SCALE = 1.6;   // peak magnification under the cursor
const RADIUS = 95;       // px falloff radius of the wave
const LERP = 0.35;       // smoothing per frame
const TRIGGER_W = 4;     // px hot-edge width at the right of the screen

function fileIcon(name) {
    return new Gio.FileIcon({file: Gio.File.new_for_path(GLib.build_filenamev([ICON_DIR, name]))});
}

export default class CyberDragonDock extends Extension {
    enable() {
        this._destroyed = false;
        this._shown = false;
        this._active = false;
        this._tickId = 0;
        this._hideTimeout = 0;
        this._heightId = 0;
        this._flyout = null;
        this._focusIdx = -1;
        this._cats = [];
        this._buildBar();
        this._buildTrigger();
        this._buildHandle();
        this._reposition();

        // Show briefly at startup so the custom icon textures load now (prevents a
        // blank/glitchy first reveal), then auto-hide unless the user engages.
        this._shown = true;
        this._active = true;
        if (this._handle)
            this._handle.hide();
        this._bar.show();
        this._bar.opacity = 255;
        this._bar.translation_x = 0;
        this._tickId = GLib.timeout_add(GLib.PRIORITY_DEFAULT, 16, () => this._tick());
        this._hideTimeout = GLib.timeout_add(GLib.PRIORITY_DEFAULT, 1400, () => {
            this._hideTimeout = 0;
            this._hide();
            return GLib.SOURCE_REMOVE;
        });

        this._monitorsId = Main.layoutManager.connect('monitors-changed', () => this._reposition());
    }

    disable() {
        this._destroyed = true;
        this._cancelHide();
        this._stopTicker();
        if (this._monitorsId) {
            Main.layoutManager.disconnect(this._monitorsId);
            this._monitorsId = 0;
        }
        this._destroyFlyout();
        if (this._trigger) {
            Main.layoutManager.removeChrome(this._trigger);
            this._trigger.destroy();
            this._trigger = null;
        }
        if (this._handle) {
            Main.layoutManager.removeChrome(this._handle);
            this._handle.destroy();
            this._handle = null;
        }
        if (this._bar) {
            if (this._heightId) {
                this._bar.disconnect(this._heightId);
                this._heightId = 0;
            }
            Main.layoutManager.removeChrome(this._bar);
            this._bar.destroy();
            this._bar = null;
        }
        this._cats = [];
    }

    _buildBar() {
        this._bar = new St.BoxLayout({
            vertical: true,
            reactive: true,
            track_hover: true,
            style_class: 'cd-dock',
        });

        for (const cat of CATEGORIES) {
            const btn = new St.Button({style_class: 'cd-dock-item cd-cat', can_focus: true, reactive: true, track_hover: true});
            const icon = new St.Icon({gicon: fileIcon(cat.icon), icon_size: ICON_SIZE});
            icon.set_pivot_point(1.0, 0.5); // grows leftward ("maju")
            btn.set_child(icon);
            const entry = {cat, btn, icon, cur: 1.0};
            btn.connect('enter-event', () => this._reveal());
            btn.connect('motion-event', () => this._reveal());
            btn.connect('leave-event', () => this._scheduleHide());
            btn.connect('clicked', () => {
                this._reveal();
                this._focusIdx = this._cats.indexOf(entry);
                this._showFlyout(entry.cat, entry.btn);
            });
            this._cats.push(entry);
            this._bar.add_child(btn);
        }

        this._bar.add_child(new St.Widget({style_class: 'cd-dock-sep'}));

        for (const id of PINNED) {
            const app = Shell.AppSystem.get_default().lookup_app(id);
            if (!app)
                continue;
            const btn = new St.Button({style_class: 'cd-dock-item', can_focus: true, track_hover: true});
            btn.set_child(new St.Icon({gicon: app.get_icon(), icon_size: ICON_SIZE}));
            btn.connect('enter-event', () => this._cancelHide());
            btn.connect('clicked', () => {
                this._hide();
                app.activate();
            });
            this._bar.add_child(btn);
        }

        this._bar.connect('enter-event', () => this._reveal());
        this._bar.connect('motion-event', () => this._reveal());
        this._bar.connect('leave-event', () => this._scheduleHide());

        Main.layoutManager.addChrome(this._bar, {affectsStruts: false, affectsInputRegion: true});
        this._heightId = this._bar.connect('notify::height', () => this._reposition());
    }

    _buildTrigger() {
        // Invisible hot edge at the right of the screen that reveals the dock.
        this._trigger = new St.Widget({reactive: true, style_class: 'cd-trigger'});
        this._trigger.connect('enter-event', () => this._reveal());
        Main.layoutManager.addChrome(this._trigger, {affectsStruts: false, affectsInputRegion: true});
    }

    _buildHandle() {
        // Small always-visible dragon tab so users know a dock lives at the right edge.
        this._handle = new St.Button({reactive: true, track_hover: true, can_focus: true, style_class: 'cd-handle'});
        this._handle.set_child(new St.Icon({
            gicon: new Gio.FileIcon({file: Gio.File.new_for_path('/home/zyr/Pictures/CyberDragon/emblem-logo.png')}),
            icon_size: 28,
        }));
        this._handle.connect('enter-event', () => this._reveal());
        this._handle.connect('clicked', () => this._reveal());
        Main.layoutManager.addChrome(this._handle, {affectsStruts: false, affectsInputRegion: true});
    }

    _reveal() {
        this._cancelHide();
        if (this._shown)
            return;
        this._shown = true;
        this._active = true;

        if (this._handle)
            this._handle.hide();

        for (const e of this._cats) {
            e.cur = 1.0;
            e.icon.opacity = 255;
            e.icon.scale_x = 1.0;
            e.icon.scale_y = 1.0;
        }

        const off = (this._bar.width || 200) + 16;
        this._bar.show();
        this._bar.remove_all_transitions();
        this._bar.translation_x = off;
        this._bar.opacity = 0;
        this._bar.ease({
            translation_x: 0,
            opacity: 255,
            duration: 220,
            mode: Clutter.AnimationMode.EASE_OUT_CUBIC,
        });

        if (!this._tickId)
            this._tickId = GLib.timeout_add(GLib.PRIORITY_DEFAULT, 16, () => this._tick());
    }

    _hide() {
        this._shown = false;
        this._active = false;
        this._stopTicker();
        this._focusIdx = -1;
        this._destroyFlyout();

        for (const e of this._cats) {
            e.cur = 1.0;
            e.icon.remove_all_transitions();
            e.icon.scale_x = 1.0;
            e.icon.scale_y = 1.0;
        }

        if (!this._bar)
            return;
        const off = (this._bar.width || 200) + 16;
        this._bar.remove_all_transitions();
        this._bar.ease({
            translation_x: off,
            opacity: 0,
            duration: 200,
            mode: Clutter.AnimationMode.EASE_IN_CUBIC,
            onComplete: () => {
                if (!this._shown && this._bar)
                    this._bar.hide();
                if (!this._shown && this._handle)
                    this._handle.show();
            },
        });
    }

    _stopTicker() {
        if (this._tickId) {
            GLib.source_remove(this._tickId);
            this._tickId = 0;
        }
    }

    _tick() {
        if (this._destroyed || !this._active) {
            this._tickId = 0;
            return GLib.SOURCE_REMOVE;
        }
        let py;
        try {
            const p = global.get_pointer();
            py = p[1];
        } catch (e) {
            return GLib.SOURCE_CONTINUE;
        }

        let lastBottom = 0;
        const last = this._cats[this._cats.length - 1];
        try {
            const [, ly] = last.btn.get_transformed_position();
            lastBottom = ly + last.btn.height;
        } catch (e) {}
        const inPinnedZone = py > lastBottom + 14;

        let nearest = -1;
        let nd = Infinity;
        for (let i = 0; i < this._cats.length; i++) {
            const e = this._cats[i];
            let cy;
            try {
                const [, by] = e.btn.get_transformed_position();
                cy = by + e.btn.height / 2;
            } catch (err) {
                continue;
            }
            const dist = Math.abs(py - cy);
            let target = 1.0;
            if (!inPinnedZone) {
                const t = dist / RADIUS;
                const f = t >= 1 ? 0 : (Math.cos(t * Math.PI) + 1) / 2;
                target = 1.0 + (MAX_SCALE - 1.0) * f;
            }
            e.cur += (target - e.cur) * LERP;
            e.icon.scale_x = e.cur;
            e.icon.scale_y = e.cur;
            if (!inPinnedZone && dist < nd) {
                nd = dist;
                nearest = i;
            }
        }

        if (inPinnedZone) {
            if (this._focusIdx !== -1) {
                this._focusIdx = -1;
                this._destroyFlyout();
            }
        } else if (nearest !== -1 && nearest !== this._focusIdx) {
            this._focusIdx = nearest;
            this._showFlyout(this._cats[nearest].cat, this._cats[nearest].btn);
        }

        return GLib.SOURCE_CONTINUE;
    }

    _reposition() {
        const mon = Main.layoutManager.primaryMonitor;
        if (!mon)
            return;
        if (this._bar) {
            const [, natW] = this._bar.get_preferred_width(-1);
            const [, natH] = this._bar.get_preferred_height(-1);
            const w = this._bar.width || natW;
            const h = this._bar.height || natH;
            const x = mon.x + mon.width - w - 6;
            const y = mon.y + Math.floor((mon.height - h) / 2);
            this._bar.set_position(Math.round(x), Math.round(y));
        }
        if (this._trigger) {
            this._trigger.set_position(mon.x + mon.width - TRIGGER_W, mon.y);
            this._trigger.set_size(TRIGGER_W, mon.height);
        }
        if (this._handle) {
            const [, hnatH] = this._handle.get_preferred_height(-1);
            const [, hnatW] = this._handle.get_preferred_width(-1);
            const hh = this._handle.height || hnatH;
            const hw = this._handle.width || hnatW;
            this._handle.set_position(Math.round(mon.x + mon.width - hw), Math.round(mon.y + (mon.height - hh) / 2));
        }
    }

    _appsFor(cat) {
        const result = [];
        for (const info of Gio.AppInfo.get_all()) {
            try {
                if (!info.should_show())
                    continue;
                const raw = info.get_categories() || '';
                const cats = raw.toLowerCase().split(';').filter(c => c.length > 0);
                if (!cat.tokens.some(t => cats.includes(t)))
                    continue;
                result.push(info);
            } catch (e) {
                // ignore malformed entries
            }
        }
        result.sort((a, b) => {
            const an = (a.get_display_name() || '').toLowerCase();
            const bn = (b.get_display_name() || '').toLowerCase();
            return an.localeCompare(bn);
        });
        return result;
    }

    _showFlyout(cat, btn) {
        this._destroyFlyout();

        const box = new St.BoxLayout({
            vertical: true,
            reactive: true,
            track_hover: true,
            style_class: 'cd-flyout',
        });
        box.add_child(new St.Label({
            text: cat.label,
            style_class: 'cd-flyout-title',
            x_align: Clutter.ActorAlign.START,
        }));

        const apps = this._appsFor(cat);
        if (apps.length === 0)
            box.add_child(new St.Label({text: '(kosong)', style_class: 'cd-flyout-empty', x_align: Clutter.ActorAlign.START}));

        for (const info of apps) {
            const rowBtn = new St.Button({
                style_class: 'cd-flyout-row',
                can_focus: true,
                track_hover: true,
                x_expand: true,
                x_align: Clutter.ActorAlign.FILL,
            });
            const rb = new St.BoxLayout({vertical: false, x_expand: true, x_align: Clutter.ActorAlign.START});
            rb.add_child(new St.Icon({gicon: info.get_icon(), icon_size: 22, style_class: 'cd-flyout-icon'}));
            rb.add_child(new St.Label({
                text: info.get_display_name() || info.get_name() || '',
                y_align: Clutter.ActorAlign.CENTER,
                x_align: Clutter.ActorAlign.START,
                style_class: 'cd-flyout-label',
            }));
            rowBtn.set_child(rb);
            const captured = info;
            rowBtn.connect('clicked', () => {
                this._hide();
                try {
                    const ctx = global.create_app_launch_context(0, -1);
                    captured.launch([], ctx);
                } catch (e) {
                    logError(e, 'CyberDragonDock launch failed');
                }
            });
            box.add_child(rowBtn);
        }

        box.connect('enter-event', () => this._cancelHide());
        box.connect('leave-event', () => this._scheduleHide());

        Main.layoutManager.addChrome(box, {affectsStruts: false, affectsInputRegion: true});
        this._flyout = box;

        const [, natW] = box.get_preferred_width(-1);
        const [, natH] = box.get_preferred_height(-1);
        const [bx] = this._bar.get_transformed_position();
        let btny = 0;
        try {
            const [, ty] = btn.get_transformed_position();
            btny = ty;
        } catch (e) {}
        const mon = Main.layoutManager.primaryMonitor;

        let fx = bx - natW - 10;
        if (fx < mon.x + 4)
            fx = mon.x + 4;
        let fy = btny + (btn.height / 2) - (natH / 2);
        if (fy < mon.y + 4)
            fy = mon.y + 4;
        if (fy + natH > mon.y + mon.height - 4)
            fy = mon.y + mon.height - natH - 4;
        box.set_position(Math.round(fx), Math.round(fy));

        box.set_pivot_point(1, 0.5);
        box.opacity = 0;
        box.translation_x = 20;
        box.ease({
            opacity: 255,
            translation_x: 0,
            duration: 160,
            mode: Clutter.AnimationMode.EASE_OUT_QUAD,
        });
    }

    _destroyFlyout() {
        if (!this._flyout)
            return;
        const f = this._flyout;
        this._flyout = null;
        Main.layoutManager.removeChrome(f);
        f.destroy();
    }

    _scheduleHide() {
        this._cancelHide();
        this._hideTimeout = GLib.timeout_add(GLib.PRIORITY_DEFAULT, 260, () => {
            this._hideTimeout = 0;
            this._hide();
            return GLib.SOURCE_REMOVE;
        });
    }

    _cancelHide() {
        if (this._hideTimeout) {
            GLib.source_remove(this._hideTimeout);
            this._hideTimeout = 0;
        }
    }
}
