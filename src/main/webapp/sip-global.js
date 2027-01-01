(function () {
	if (typeof SIP === "undefined") {
		console.error("[SIP] sip.min.js n'est pas chargé");
		return;
	}

	const extension = window.SIP_USER;
	const password = window.SIP_PASSWORD;
	const wsUrl = window.SIP_WS;

	if (!extension || !password || !wsUrl) {
		console.warn("[SIP] Variables manquantes");
		return;
	}

	const WS_HOST = wsUrl.replace(/^wss?:\/\//, "").split(":")[0];
	const { UserAgent, Registerer } = SIP;

	const userAgent = new UserAgent({
		uri: UserAgent.makeURI("sip:" + extension + "@" + WS_HOST),
		transportOptions: { server: wsUrl },
		authorizationUsername: extension,
		authorizationPassword: password,
		displayName: extension,
		sessionDescriptionHandlerFactoryOptions: {
			peerConnectionConfiguration: {
				iceServers: [{ urls: "stun:stun.l.google.com:19302" }]
			}
		}
	});

	window.SIP_UA = userAgent;

	userAgent.delegate = {
		onInvite(invitation) {
			const caller = invitation.remoteIdentity.uri.user || "inconnu";
			sessionStorage.setItem("pendingCaller", caller);
			window.__pendingInvitation = invitation;

			const autoAnswer = new URLSearchParams(window.location.search).get("autoAnswer") === "true";
			if (autoAnswer) {
				acceptAndRedirect(invitation, caller);
			} else {
				showIncomingPopup(caller, invitation);
			}
		}
	};

	function acceptAndRedirect(invitation, caller) {
		sessionStorage.setItem("acceptPending", "1");
		sessionStorage.setItem("pendingCaller", caller);
		invitation.accept({
			sessionDescriptionHandlerOptions: {
				constraints: { audio: true, video: true }
			}
		});
		setTimeout(() => {
			window.location.href = "Appel.jsp?accept=1&to=" + encodeURIComponent(caller);
		}, 300);
	}

	function showIncomingPopup(caller, invitation) {
		let popup = document.getElementById("incomingPopup");
		if (!popup) {
			popup = document.createElement("div");
			popup.id = "incomingPopup";
			popup.className = "incoming-popup";
			popup.innerHTML = `
				<div class="incoming-card">
					<h3>Antso avy amin'i <span id="callerName">?</span></h3>
					<p>Voaray ny antso ?</p>
					<div class="incoming-buttons">
						<button id="acceptCall" class="accept-btn">Voaray</button>
						<button id="rejectCall" class="reject-btn">Tsia</button>
					</div>
				</div>
			`;
			document.body.appendChild(popup);
		}
		popup.style.display = "flex";
		document.getElementById("callerName").innerText = caller;

		document.getElementById("acceptCall").onclick = () => {
			popup.style.display = "none";
			acceptAndRedirect(invitation, caller);
		};
		document.getElementById("rejectCall").onclick = () => {
			popup.style.display = "none";
			invitation.reject();
			window.__pendingInvitation = null;
			sessionStorage.removeItem("pendingCaller");
		};
	}

	(async function register() {
		try {
			await userAgent.start();
			const registerer = new Registerer(userAgent);
			await registerer.register();
			console.log("[SIP] Enregistré :", extension);
		} catch (e) {
			console.error("[SIP] Erreur enregistrement :", e);
		}
	})();
})();
