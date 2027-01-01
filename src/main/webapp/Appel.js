const { UserAgent, Registerer, Inviter, SessionState } = SIP;

const MY_EXTENSION = window.MY_EXTENSION;
const MY_PASSWORD = window.MY_PASSWORD;
const ASTERISK_WS = window.ASTERISK_WS;
const TARGET_EXTENSION = window.TARGET_EXTENSION;
const WS_HOST = ASTERISK_WS.replace(/^wss?:\/\//, "").split(":")[0];

let userAgent;
let registerer;
let currentSession = null;

function setStatus(msg) {
	document.getElementById("status").innerText = "Toe-javatra : " + msg;
}

// 1. Créer le UserAgent
userAgent = new UserAgent({
	uri: UserAgent.makeURI("sip:" + MY_EXTENSION + "@" + WS_HOST),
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

// 2. Afficher la vidéo locale immédiatement (avant l'appel)
async function showLocalVideo() {
	try {
		const stream = await navigator.mediaDevices.getUserMedia({
			audio: true,
			video: true
		});
		const localVideo = document.getElementById("localVideo");
		localVideo.srcObject = stream;
		localVideo.play().catch(err => console.warn("local play:", err));
		console.log("Flux local attaché");
		return stream;
	} catch (err) {
		console.error("Erreur getUserMedia :", err);
		setStatus("Erreur caméra : " + err.message);
		return null;
	}
}

// 3. Attacher les médias (local + distant) une fois la session établie
function attachMedia(session) {
	const sdh = session.sessionDescriptionHandler;
	if (!sdh) {
		console.error("SDH indisponible");
		return;
	}

	const localVideo = document.getElementById("localVideo");
	const remoteVideo = document.getElementById("remoteVideo");

	// Flux local
	if (sdh.localMediaStream) {
		localVideo.srcObject = sdh.localMediaStream;
		localVideo.play().catch(err => console.warn("local play:", err));
	} else {
		console.warn("localMediaStream indisponible");
	}

	// Flux distant
	if (sdh.remoteMediaStream) {
		remoteVideo.srcObject = sdh.remoteMediaStream;
		remoteVideo.play().catch(err => console.warn("remote play:", err));
	} else {
		console.warn("remoteMediaStream indisponible");
		const pc = sdh.peerConnection;
		if (pc) {
			const stream = new MediaStream();
			pc.getReceivers().forEach(r => {
				if (r.track) stream.addTrack(r.track);
			});
			if (stream.getTracks().length > 0) {
				remoteVideo.srcObject = stream;
				remoteVideo.play().catch(err => console.warn("remote play:", err));
			}
		}
	}

	document.getElementById("remoteName").innerText =
		session.remoteIdentity.uri.user || "inconnu";
}

// 4. Surveiller l'état de la session
function manageSession(session) {
	session.stateChange.addListener((state) => {
		console.log("État de la session :", state);

		if (state === SessionState.Established) {
			attachMedia(session);
			setStatus("Antso mifandray");
			document.getElementById("callButton").disabled = true;
			document.getElementById("hangupButton").disabled = false;
		} else if (state === SessionState.Terminated) {
			if (currentSession === session) {
				currentSession = null;
			}
			document.getElementById("localVideo").srcObject = null;
			document.getElementById("remoteVideo").srcObject = null;
			document.getElementById("callButton").disabled = false;
			document.getElementById("hangupButton").disabled = true;
			setStatus("Tapitra ny antso");
		}
	});
}

// 5. Écouter les appels entrants
userAgent.delegate = {
	onInvite(invitation) {
		const caller = invitation.remoteIdentity.uri.user || "inconnu";
		const accept = confirm("Antso avy amin'i " + caller + ". Voaray ?");

		if (accept) {
			currentSession = invitation;
			manageSession(invitation);

			invitation.accept({
				sessionDescriptionHandlerOptions: {
					constraints: { audio: true, video: true }
				}
			}).then(() => {
				console.log("Antso voaray");
				setStatus("Antso voaray");
				document.getElementById("hangupButton").disabled = false;
			}).catch(err => {
				console.error("Erreur acceptation :", err);
				setStatus("Erreur : " + err.message);
			});
		} else {
			invitation.reject();
		}
	}
};

// 6. Enregistrement SIP
async function init() {
	try {
		await userAgent.start();
		registerer = new Registerer(userAgent);
		await registerer.register();
		setStatus("Tafirahy (" + MY_EXTENSION + ")");
	} catch (err) {
		console.error("Erreur enregistrement :", err);
		setStatus("Erreur enregistrement : " + err.message);
	}
}

// 7. Passer un appel
document.getElementById("callButton").onclick = async () => {
	try {
		// Afficher d'abord la vidéo locale
		await showLocalVideo();

		// Créer l'Inviter
		const targetUri = UserAgent.makeURI("sip:" + TARGET_EXTENSION + "@" + WS_HOST);
		const inviter = new Inviter(userAgent, targetUri, {
			sessionDescriptionHandlerOptions: {
				constraints: { audio: true, video: true }
			}
		});

		currentSession = inviter;
		manageSession(inviter);

		document.getElementById("callButton").disabled = true;

		await inviter.invite();
		setStatus("Eo am-piantsoana...");
	} catch (err) {
		console.error("Erreur appel :", err);
		setStatus("Erreur appel : " + err.message);
		currentSession = null;
		document.getElementById("callButton").disabled = false;
	}
};

// 8. Raccrocher
document.getElementById("hangupButton").onclick = hangup;

async function hangup() {
	const session = currentSession;
	if (!session) return;
	currentSession = null;

	try {
		if (session.state === SessionState.Established) {
			await session.bye();
		} else if (session instanceof Inviter) {
			await session.cancel();
		} else {
			await session.reject();
		}
	} catch (err) {
		console.error("Erreur raccrochage :", err);
	}

	document.getElementById("localVideo").srcObject = null;
	document.getElementById("remoteVideo").srcObject = null;
	document.getElementById("callButton").disabled = false;
	document.getElementById("hangupButton").disabled = true;
	setStatus("Tapitra ny antso");
}

// 9. Démarrer
init();
