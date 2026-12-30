#!/usr/bin/env python3
"""
PolarFire SoC Parallel LCD + IMX219 Camera Control GUI.

Requires:
    pip install pyserial
"""

from __future__ import annotations

import queue
import re
import threading
import tkinter as tk
from tkinter import messagebox, ttk
from tkinter.scrolledtext import ScrolledText

import serial
import serial.tools.list_ports

STATE_RE = re.compile(
    r"\[STATE\]\s+LIVE=(\d)\s+STREAM=(\d)\s+CHIP=(0x[0-9A-Fa-f]+)"
)
ISP_RE = re.compile(
    r"\[ISP\]\s+R=(\d+)\s+G=(\d+)\s+B=(\d+)\s+CCM=(\d)\s+GAMMA=(\d)\s+HFLIP=(\d)"
)
CHIP_ID_RE = re.compile(r"IMX219 Chip ID\s*=\s*(0x[0-9A-Fa-f]+)")

BG = "#181B20"
PANEL = "#22262E"
INPUT_BG = "#111418"
FG = "#E6EAF0"
MUTED = "#9AA4B2"
ACCENT = "#3B82F6"
GREEN = "#22C55E"
AMBER = "#F59E0B"
RED = "#EF4444"


class CamLcdGui:
    def __init__(self, root: tk.Tk) -> None:
        self.root = root
        self.root.title("PolarFire SoC LCD & IMX219 Camera Control")
        self.root.geometry("980x640")
        self.root.minsize(860, 560)
        self.root.configure(bg=BG)

        self.ser: serial.Serial | None = None
        self.rx_thread: threading.Thread | None = None
        self.stop_event = threading.Event()
        self.rx_queue: queue.Queue[str] = queue.Queue()
        self.rx_line_buf = ""

        self._syncing_ui = False
        self._slider_after_ids: dict[str, str] = {}

        self.port_var = tk.StringVar()
        self.baud_var = tk.StringVar(value="115200")
        self.autoscroll_var = tk.BooleanVar(value=True)

        self.wb_r_var = tk.IntVar(value=410)
        self.wb_g_var = tk.IntVar(value=272)
        self.wb_b_var = tk.IntVar(value=272)
        self.ccm_var = tk.IntVar(value=1)
        self.gamma_var = tk.IntVar(value=1)
        self.hflip_var = tk.IntVar(value=1)

        self._configure_style()
        self._build_ui()
        self.refresh_ports()
        self._set_controls_enabled(False)

        self.root.protocol("WM_DELETE_WINDOW", self.on_close)
        self.root.after(30, self._poll_rx_queue)

    def _configure_style(self) -> None:
        style = ttk.Style(self.root)
        style.theme_use("clam")

        style.configure(".", background=BG, foreground=FG, font=("Segoe UI", 9))
        style.configure("TFrame", background=BG)
        style.configure("Panel.TFrame", background=PANEL)
        style.configure("TLabel", background=BG, foreground=FG)
        style.configure("Panel.TLabel", background=PANEL, foreground=FG)
        style.configure("Muted.TLabel", background=PANEL, foreground=MUTED)
        style.configure(
            "TLabelframe",
            background=PANEL,
            foreground=FG,
            borderwidth=1,
            relief="solid",
        )
        style.configure(
            "TLabelframe.Label",
            background=PANEL,
            foreground="#93C5FD",
            font=("Segoe UI", 9, "bold"),
        )
        style.configure(
            "TButton",
            background="#2E3440",
            foreground=FG,
            padding=(10, 7),
            borderwidth=0,
        )
        style.map(
            "TButton",
            background=[("active", "#3B4252"), ("disabled", "#1E222A")],
            foreground=[("disabled", "#5E6775")],
        )
        style.configure(
            "Accent.TButton",
            background=ACCENT,
            foreground="#FFFFFF",
            padding=(10, 7),
            borderwidth=0,
        )
        style.map(
            "Accent.TButton",
            background=[("active", "#2563EB"), ("disabled", "#1E222A")],
            foreground=[("disabled", "#5E6775")],
        )
        style.configure(
            "Danger.TButton",
            background="#B91C1C",
            foreground="#FFFFFF",
            padding=(10, 7),
            borderwidth=0,
        )
        style.map(
            "Danger.TButton",
            background=[("active", "#991B1B"), ("disabled", "#1E222A")],
            foreground=[("disabled", "#5E6775")],
        )
        style.configure("TCheckbutton", background=PANEL, foreground=FG)
        style.map("TCheckbutton", background=[("active", PANEL)])
        style.configure(
            "TCombobox",
            fieldbackground=INPUT_BG,
            background="#2E3440",
            foreground=FG,
            arrowcolor=FG,
        )
        style.configure("Horizontal.TScale", background=PANEL, troughcolor=INPUT_BG)

    def _build_ui(self) -> None:
        # ---- Top Connection Bar ----
        top = ttk.Frame(self.root, style="Panel.TFrame", padding=(10, 8))
        top.pack(fill="x", padx=10, pady=(10, 6))

        ttk.Label(top, text="Port:", style="Panel.TLabel").pack(side="left", padx=(0, 4))
        self.port_combo = ttk.Combobox(
            top, textvariable=self.port_var, width=28, state="readonly"
        )
        self.port_combo.pack(side="left", padx=(0, 6))

        ttk.Button(top, text="Refresh", command=self.refresh_ports).pack(
            side="left", padx=(0, 10)
        )

        ttk.Label(top, text="Baud:", style="Panel.TLabel").pack(side="left", padx=(0, 4))
        self.baud_combo = ttk.Combobox(
            top,
            textvariable=self.baud_var,
            values=("115200", "230400", "460800", "921600"),
            width=9,
            state="readonly",
        )
        self.baud_combo.pack(side="left", padx=(0, 8))

        self.connect_btn = ttk.Button(
            top, text="Connect", style="Accent.TButton", command=self.toggle_connection
        )
        self.connect_btn.pack(side="left", padx=(0, 6))

        self.sync_btn = ttk.Button(
            top, text="Sync", command=lambda: self.send_command("!S\n")
        )
        self.sync_btn.pack(side="left")

        self.conn_badge = tk.Label(
            top,
            text="DISCONNECTED",
            bg="#3F1D1D",
            fg=RED,
            padx=10,
            pady=4,
            font=("Consolas", 9, "bold"),
        )
        self.conn_badge.pack(side="right")

        # ---- Hardware Status Strip (Chip ID, Camera Ready, Live State) ----
        status_bar = ttk.Frame(self.root, style="Panel.TFrame", padding=(10, 6))
        status_bar.pack(fill="x", padx=10, pady=(0, 8))

        self.chip_badge = tk.Label(
            status_bar,
            text="IMX219 Chip ID: --",
            bg="#2E3440",
            fg=MUTED,
            padx=12,
            pady=4,
            font=("Consolas", 10, "bold"),
        )
        self.chip_badge.pack(side="left", padx=(0, 8))

        self.stream_badge = tk.Label(
            status_bar,
            text="CAMERA: NOT READY",
            bg="#2E3440",
            fg=MUTED,
            padx=12,
            pady=4,
            font=("Consolas", 10, "bold"),
        )
        self.stream_badge.pack(side="left", padx=(0, 8))

        self.live_badge = tk.Label(
            status_bar,
            text="LIVE: OFF",
            bg="#2E3440",
            fg=MUTED,
            padx=12,
            pady=4,
            font=("Consolas", 10, "bold"),
        )
        self.live_badge.pack(side="left")

        # ---- Main Split Body ----
        body = ttk.Frame(self.root)
        body.pack(fill="both", expand=True, padx=10, pady=(0, 10))
        body.columnconfigure(1, weight=1)
        body.rowconfigure(0, weight=1)

        left = ttk.Frame(body)
        left.grid(row=0, column=0, sticky="ns", padx=(0, 8))

        self.interactive_widgets: list[tk.Widget] = [self.sync_btn]

        # Display & Capture Controls (only the 4 requested options)
        ctrl_box = ttk.Labelframe(left, text="Display & Capture Controls", padding=10)
        ctrl_box.pack(fill="x", pady=(0, 8))

        actions = [
            ("1. Display Color Bar", "!1\n", "TButton"),
            ("2. Show 1 Frame", "!2\n", "Accent.TButton"),
            ("3. Live", "!3\n", "Accent.TButton"),
            ("4. Stop Live", "!4\n", "Danger.TButton"),
        ]
        for label, payload, style_name in actions:
            btn = ttk.Button(
                ctrl_box,
                text=label,
                style=style_name,
                command=lambda p=payload: self.send_command(p),
                width=30,
            )
            btn.pack(fill="x", pady=3)
            self.interactive_widgets.append(btn)

        # Color Correction Panel
        isp_box = ttk.Labelframe(left, text="Color Correction (ISP)", padding=10)
        isp_box.pack(fill="both", expand=True)

        awb_row = ttk.Frame(isp_box, style="Panel.TFrame")
        awb_row.pack(fill="x", pady=(0, 8))
        btn_awb = ttk.Button(
            awb_row,
            text="Auto White Balance",
            style="Accent.TButton",
            command=lambda: self.send_command("!W\n"),
        )
        btn_awb.pack(side="left", fill="x", expand=True, padx=(0, 4))

        btn_reset = ttk.Button(
            awb_row,
            text="Reset",
            command=lambda: self.send_command("!D\n"),
        )
        btn_reset.pack(side="left")
        self.interactive_widgets.extend([btn_awb, btn_reset])

        self.r_val_lbl = self._add_gain_slider(isp_box, "Red Gain", "R", self.wb_r_var)
        self.g_val_lbl = self._add_gain_slider(isp_box, "Green Gain", "G", self.wb_g_var)
        self.b_val_lbl = self._add_gain_slider(isp_box, "Blue Gain", "B", self.wb_b_var)

        toggles = ttk.Frame(isp_box, style="Panel.TFrame")
        toggles.pack(fill="x", pady=(8, 0))

        chk_ccm = ttk.Checkbutton(
            toggles,
            text="3x3 IMX219 Color Correction Matrix (CCM)",
            variable=self.ccm_var,
            command=lambda: self._on_toggle("C", self.ccm_var),
        )
        chk_ccm.pack(anchor="w", pady=2)

        chk_gamma = ttk.Checkbutton(
            toggles,
            text="sRGB Gamma LUT",
            variable=self.gamma_var,
            command=lambda: self._on_toggle("Y", self.gamma_var),
        )
        chk_gamma.pack(anchor="w", pady=2)

        chk_flip = ttk.Checkbutton(
            toggles,
            text="Horizontal Un-Mirror",
            variable=self.hflip_var,
            command=lambda: self._on_toggle("M", self.hflip_var),
        )
        chk_flip.pack(anchor="w", pady=2)

        self.interactive_widgets.extend([chk_ccm, chk_gamma, chk_flip])

        # ---- Right Column: Device Status Log ----
        right = ttk.Labelframe(body, text="Device Status Log", padding=8)
        right.grid(row=0, column=1, sticky="nsew")
        right.rowconfigure(0, weight=1)
        right.columnconfigure(0, weight=1)

        self.log = ScrolledText(
            right,
            wrap="word",
            bg=INPUT_BG,
            fg=FG,
            font=("Consolas", 10),
            borderwidth=0,
            highlightthickness=0,
            state="disabled",
        )
        self.log.grid(row=0, column=0, sticky="nsew")
        self.log.tag_configure("tx", foreground="#60A5FA")
        self.log.tag_configure("isp", foreground="#34D399")
        self.log.tag_configure("state", foreground="#FBBF24")
        self.log.tag_configure("err", foreground="#F87171")
        self.log.tag_configure("info", foreground=MUTED)

        log_bar = ttk.Frame(right, style="Panel.TFrame", padding=(0, 8, 0, 0))
        log_bar.grid(row=1, column=0, sticky="ew")

        ttk.Checkbutton(
            log_bar, text="Auto-scroll", variable=self.autoscroll_var
        ).pack(side="left")

        ttk.Button(log_bar, text="Clear Log", command=self.clear_log).pack(side="right")

    def _add_gain_slider(
        self,
        parent: ttk.Widget,
        title: str,
        cmd_letter: str,
        var: tk.IntVar,
    ) -> ttk.Label:
        row = ttk.Frame(parent, style="Panel.TFrame")
        row.pack(fill="x", pady=4)

        header = ttk.Frame(row, style="Panel.TFrame")
        header.pack(fill="x")
        ttk.Label(header, text=title, style="Panel.TLabel").pack(side="left")
        val_lbl = ttk.Label(
            header,
            text=f"{var.get()} ({var.get() / 256.0:.2f}x)",
            style="Muted.TLabel",
            font=("Consolas", 9),
        )
        val_lbl.pack(side="right")

        ctrl = ttk.Frame(row, style="Panel.TFrame")
        ctrl.pack(fill="x", pady=(2, 0))

        btn_dec = ttk.Button(
            ctrl,
            text="-16",
            width=4,
            command=lambda c=cmd_letter, v=var, l=val_lbl: self._nudge_gain(c, v, l, -16),
        )
        btn_dec.pack(side="left", padx=(0, 4))

        scale = ttk.Scale(
            ctrl,
            from_=128,
            to=768,
            orient="horizontal",
            variable=var,
            command=lambda raw, c=cmd_letter, l=val_lbl: self._on_slider_move(c, raw, l),
        )
        scale.pack(side="left", fill="x", expand=True, padx=2)

        btn_inc = ttk.Button(
            ctrl,
            text="+16",
            width=4,
            command=lambda c=cmd_letter, v=var, l=val_lbl: self._nudge_gain(c, v, l, 16),
        )
        btn_inc.pack(side="left", padx=(4, 0))

        self.interactive_widgets.extend([btn_dec, scale, btn_inc])
        return val_lbl

    def _update_gain_label(self, lbl: ttk.Label, val: int) -> None:
        lbl.configure(text=f"{val} ({val / 256.0:.2f}x)")

    def _nudge_gain(
        self, cmd_letter: str, var: tk.IntVar, lbl: ttk.Label, delta: int
    ) -> None:
        new_val = max(128, min(768, var.get() + delta))
        self._syncing_ui = True
        var.set(new_val)
        self._syncing_ui = False
        self._update_gain_label(lbl, new_val)
        self.send_command(f"!{cmd_letter}{new_val}\n")

    def _on_slider_move(self, cmd_letter: str, raw: str, lbl: ttk.Label) -> None:
        val = int(round(float(raw)))
        self._update_gain_label(lbl, val)
        if self._syncing_ui:
            return

        prev = self._slider_after_ids.get(cmd_letter)
        if prev is not None:
            self.root.after_cancel(prev)
        self._slider_after_ids[cmd_letter] = self.root.after(
            100, lambda c=cmd_letter, v=val: self.send_command(f"!{c}{v}\n")
        )

    def _on_toggle(self, cmd_letter: str, var: tk.IntVar) -> None:
        if self._syncing_ui:
            return
        self.send_command(f"!{cmd_letter}{1 if var.get() else 0}\n")

    def _set_controls_enabled(self, enabled: bool) -> None:
        state = "normal" if enabled else "disabled"
        for w in self.interactive_widgets:
            try:
                w.configure(state=state)
            except tk.TclError:
                pass

    def _update_chip_badge(self, chip_hex: str) -> None:
        if chip_hex.lower() == "0x0219":
            self.chip_badge.configure(
                text=f"IMX219 Chip ID: {chip_hex} (OK)",
                bg="#143322",
                fg=GREEN,
            )
        elif chip_hex.lower() == "0x0000":
            self.chip_badge.configure(
                text="IMX219 Chip ID: NOT DETECTED",
                bg="#3F1D1D",
                fg=RED,
            )
        else:
            self.chip_badge.configure(
                text=f"IMX219 Chip ID: {chip_hex} (ERR)",
                bg="#3F2E14",
                fg=AMBER,
            )

    def refresh_ports(self) -> None:
        ports = serial.tools.list_ports.comports()
        items = [f"{p.device} - {p.description}" for p in ports]
        self.port_combo["values"] = items
        if items and self.port_var.get() not in items:
            self.port_var.set(items[0])
        elif not items:
            self.port_var.set("")

    def toggle_connection(self) -> None:
        if self.ser and self.ser.is_open:
            self.disconnect()
        else:
            self.connect()

    def connect(self) -> None:
        selection = self.port_var.get().strip()
        if not selection:
            messagebox.showwarning("No Port", "Select a COM port first.")
            return

        device = selection.split(" - ", 1)[0].strip()
        baud = int(self.baud_var.get())

        try:
            self.ser = serial.Serial(device, baudrate=baud, timeout=0.05)
        except serial.SerialException as exc:
            messagebox.showerror("Connection Failed", str(exc))
            return

        self.stop_event.clear()
        self.rx_line_buf = ""
        self.rx_thread = threading.Thread(target=self._rx_worker, daemon=True)
        self.rx_thread.start()

        self.connect_btn.configure(text="Disconnect", style="Danger.TButton")
        self.conn_badge.configure(text=f"CONNECTED ({device})", bg="#143322", fg=GREEN)
        self._set_controls_enabled(True)
        self._append_log(f"[GUI] Connected to {device} @ {baud} baud.\n", "info")

        # Sync Chip ID, camera ready state, and current ISP settings
        self.root.after(150, lambda: self.send_command("!S\n"))

    def disconnect(self) -> None:
        self.stop_event.set()
        if self.ser:
            try:
                self.ser.close()
            except serial.SerialException:
                pass
            self.ser = None

        self.connect_btn.configure(text="Connect", style="Accent.TButton")
        self.conn_badge.configure(text="DISCONNECTED", bg="#3F1D1D", fg=RED)
        self.chip_badge.configure(text="IMX219 Chip ID: --", bg="#2E3440", fg=MUTED)
        self.stream_badge.configure(text="CAMERA: NOT READY", bg="#2E3440", fg=MUTED)
        self.live_badge.configure(text="LIVE: OFF", bg="#2E3440", fg=MUTED)
        self._set_controls_enabled(False)
        self._append_log("[GUI] Disconnected.\n", "info")

    def _rx_worker(self) -> None:
        while not self.stop_event.is_set():
            ser = self.ser
            if ser is None or not ser.is_open:
                break
            try:
                n = ser.in_waiting
                data = ser.read(n if n > 0 else 1)
            except serial.SerialException as exc:
                self.rx_queue.put(f"[GUI] Serial error: {exc}\n")
                self.root.after(0, self.disconnect)
                break
            if data:
                self.rx_queue.put(data.decode("utf-8", errors="replace"))

    def _poll_rx_queue(self) -> None:
        try:
            while True:
                chunk = self.rx_queue.get_nowait()
                clean = chunk.replace("\r", "")
                self._append_log(clean)

                self.rx_line_buf += clean
                while "\n" in self.rx_line_buf:
                    line, self.rx_line_buf = self.rx_line_buf.split("\n", 1)
                    self._parse_telemetry_line(line.strip())
        except queue.Empty:
            pass

        self.root.after(30, self._poll_rx_queue)

    def _parse_telemetry_line(self, line: str) -> None:
        if not line:
            return

        m_state = STATE_RE.search(line)
        if m_state:
            live = int(m_state.group(1))
            stream = int(m_state.group(2))
            chip_hex = m_state.group(3)

            self._update_chip_badge(chip_hex)

            if stream:
                self.stream_badge.configure(text="CAMERA: READY", bg="#143322", fg=GREEN)
            else:
                self.stream_badge.configure(
                    text="CAMERA: NOT READY", bg="#3F1D1D", fg=RED
                )

            if live:
                self.live_badge.configure(text="LIVE: ON", bg="#143322", fg=GREEN)
            else:
                self.live_badge.configure(text="LIVE: OFF", bg="#2E3440", fg=MUTED)
            return

        m_isp = ISP_RE.search(line)
        if m_isp:
            r_val, g_val, b_val, ccm, gamma, hflip = (int(x) for x in m_isp.groups())
            self._syncing_ui = True
            self.wb_r_var.set(r_val)
            self.wb_g_var.set(g_val)
            self.wb_b_var.set(b_val)
            self.ccm_var.set(ccm)
            self.gamma_var.set(gamma)
            self.hflip_var.set(hflip)
            self._syncing_ui = False
            self._update_gain_label(self.r_val_lbl, r_val)
            self._update_gain_label(self.g_val_lbl, g_val)
            self._update_gain_label(self.b_val_lbl, b_val)
            return

        m_chip = CHIP_ID_RE.search(line)
        if m_chip:
            self._update_chip_badge(m_chip.group(1))

    def send_command(self, payload: str) -> None:
        if not self.ser or not self.ser.is_open:
            return
        try:
            self.ser.write(payload.encode("ascii"))
            self.ser.flush()
            self._append_log(f"[TX] {payload.strip()}\n", "tx")
        except serial.SerialException as exc:
            self._append_log(f"[GUI] TX failed: {exc}\n", "err")
            self.disconnect()

    def _append_log(self, text: str, tag: str | None = None) -> None:
        self.log.configure(state="normal")
        if tag is None:
            for seg in text.splitlines(keepends=True):
                if "[ISP]" in seg:
                    seg_tag = "isp"
                elif "[STATE]" in seg:
                    seg_tag = "state"
                elif "failed" in seg.lower() or "err" in seg.lower():
                    seg_tag = "err"
                else:
                    seg_tag = None
                self.log.insert("end", seg, seg_tag)
        else:
            self.log.insert("end", text, tag)
        self.log.configure(state="disabled")
        if self.autoscroll_var.get():
            self.log.see("end")

    def clear_log(self) -> None:
        self.log.configure(state="normal")
        self.log.delete("1.0", "end")
        self.log.configure(state="disabled")

    def on_close(self) -> None:
        self.disconnect()
        self.root.destroy()


def main() -> None:
    root = tk.Tk()
    CamLcdGui(root)
    root.mainloop()


if __name__ == "__main__":
    main()
