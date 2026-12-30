const { UserAgent, Inviter, SessionState } = SIP;

const MY_EXTENSION = window.MY_EXTENSION;
const MY_PASSWORD = window.MY_PASSWORD;
const ASTERISK_WS = window.ASTERISK_WS;
const TARGET_EXTENSION = window.TARGET_EXTENSION;

let userAgent;
let currentSession;

function setStatus(msg) {
	document.getElementById("status").innerText = "Toe-javatra : " + msg;
}

// 1. Créer le UserAgent SIP
userAgent = new UserAgent({
	uri: SIP.UserAgent.makeURI("sip:" + MY_EXTENSION + "@" + ASTERISK_WS.split(":")[1]),
	transportOptions: {
		server: ASTERISK_WS
	},
	authorizationUsername: MY_EXTENSION,
	authorizationPassword: MY_PASSWORD,
	displayName: MY_EXTENSION,
	sessionDescriptionHandlerFactoryOptions: {
		peerConnectionConfiguration: {
			iceServers: [{ urls: "stun:stun.l.google.com:19302" }]
		}
	}
});

// 2. Gérer les appels entrants (le pop-up !)
userAgent.delegate = {
	onInvite(invitation) {
		const accept = confirm("Antso avy amin'i " + invitation.remoteIdentity.uri.user + ". Voaray ?");
		if (accept) {
			currentSession = invitation;
			invitation.accept({
				sessionDescriptionHandlerOptions: {
					constraints: { audio: true, video: true }
				}
			});
			attachRemoteVideo(invitation);
			document.getElementById("hangupButton").disabled = false;
			setStatus("Antso voaray");
		} else {
			invitation.reject();
		}
	}
};

// 3. Enregistrement auprès d'Asterisk
userAgent.register().then(() => {
	setStatus("Tafirahy (" + MY_EXTENSION + ")");
}).catch(err => {
	setStatus("Erreur enregistrement : " + err.message);
});

// 4. Démarrer un appel
document.getElementById("callButton").onclick = async () => {
	const targetUri = SIP.UserAgent.makeURI("sip:" + TARGET_EXTENSION + "@" + ASTERISK_WS.split(":")[1]);
	const inviter = new Inviter(userAgent, targetUri, {
		sessionDescriptionHandlerOptions: {
			constraints: { audio: true, video: true }
		}
	});

	currentSession = inviter;
	attachLocalVideo(inviter);
	attachRemoteVideo(inviter);

	inviter.stateChange.addListener((state) => {
		if (state === SessionState.Established) {
			setStatus("Antso mifandray");
			document.getElementById("callButton").disabled = true;
			document.getElementById("hangupButton").disabled = false;
		} else if (state === SessionState.Terminated) {
			hangup();
		}
	});

	await inviter.invite();
	setStatus("Eo am-piantsoana...");
};

// 5. Raccrocher
document.getElementById("hangupButton").onclick = hangup;

function hangup() {
	if (currentSession) {
		try {
			if (currentSession.state === SessionState.Established) {
				currentSession.bye();
			} else {
				currentSession.cancel();
			}
		} catch (e) {}
		currentSession = null;
	}
	document.getElementById("localVideo").srcObject = null;
	document.getElementById("remoteVideo").srcObject = null;
	document.getElementById("callButton").disabled = false;
	document.getElementById("hangupButton").disabled = true;
	setStatus("Tapitra ny antso");
}

// 6. Attacher les flux vidéo
function attachLocalVideo(session) {
	session.sessionDescriptionHandler.on("peerConnection", (pc) => {
		pc.ontrack = (event) => {
			if (event.streams[0]) {
				document.getElementById("localVideo").srcObject = event.streams[0];
			}
		};
	});
}

function attachRemoteVideo(session) {
	session.sessionDescriptionHandler.on("peerConnection", (pc) => {
		pc.ontrack = (event) => {
			if (event.streams[0]) {
				document.getElementById("remoteVideo").srcObject = event.streams[0];
				document.getElementById("remoteName").innerText = session.remoteIdentity.uri.user;
			}
		};
	});
}