import QtQuick
import Quickshell
import Quickshell.Io

// Panel lateral (Wi-Fi + notificaciones) y popups de notificaciones.
//   qs ipc call panel toggle      abrir/cerrar el panel (Super+A, waybar)
//   qs ipc call panel toggleBluetooth  abrir el panel en bluetooth (Super+B)
//   qs ipc call notifs toggleDnd  no molestar (click derecho en la campana)
ShellRoot {
	Panel {
		id: panel
	}

	Popups {}

	IpcHandler {
		target: "panel"

		function toggle(): void {
			panel.open = !panel.open;
		}
		function open(): void {
			panel.open = true;
		}
		function close(): void {
			panel.open = false;
		}
		// abre el panel directo en bluetooth (o lo cierra si ya está ahí)
		function toggleBluetooth(): void {
			if (panel.open && panel.section === "bt") {
				panel.open = false;
				return;
			}
			panel.open = true; // onOpenChanged resetea a "wifi", así que va después
			panel.section = "bt";
		}
	}

	IpcHandler {
		target: "notifs"

		function toggleDnd(): void {
			Notifs.dnd = !Notifs.dnd;
		}
		function clear(): void {
			Notifs.clearAll();
		}
	}
}
