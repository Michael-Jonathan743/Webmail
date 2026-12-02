let pc;
let localStream;
let ws;

const MY_USER = window.MY_USER;
const TARGET_USER = window.TARGET_USER;
let currentTarget = TARGET_USER;
const WS_URL = "ws://" + window.SERVER_IP + ":8080/Webmail/signal";

// Manova message d'etat
function setStatus(msg) {
	document.getElementById("status").innerText = "Toe-javatra : " + msg;
}

function connectWebSocket() {
	// manomboka ny Handshake fam serveur java misy SignalEndpoint
	ws = new WebSocket(WS_URL + "?user=" + MY_USER);

	// Rehefa misy pipe etablie de ito no hijerena hoe tena connecte amle server tokoa ve
	ws.onopen = () => {
		setStatus("Tafirahy am serveur (" + MY_USER + ")");
	};

	// le PC 2 mifampipasse message vers anle anle server
	// principe anle izy misy entete sy ny tariny de decapsuler-na le izy
	ws.onmessage = async (event) => {
		const data = event.data;
		
		// maka anle mpandefa
		const firstPipe = data.indexOf("|");
		if (firstPipe === -1) return;
		const sender = data.substring(0, firstPipe);

		if (sender === "error") {
			setStatus("Erreur : Tsy connecte ilay olona.");
			return;
		}

		// de alaina ndray ilay type: le zavatra tianle nandefa message atao
		// ohatra hoe "offer" no alefany raha te anao appel
		const rest = data.substring(firstPipe + 1);
		const secondPipe = rest.indexOf("|");
		if (secondPipe === -1) return;
		const type = rest.substring(0, secondPipe);
		
		// de ato no hi-stockena ny SDP (Session Description Protocol) sy ni candidat ICE (Interactive Connection Establishment)
		// ito no mi-decrire hoe ahona sy ahona avy ny fomba hifampiresahanle PC
		const payload = JSON.parse(rest.substring(secondPipe + 1));

		if (type === "offer") {
			currentTarget = sender;
			setStatus("Antso avy amin'i " + sender + "...");
			
			// alaina ny description anle nandefa signal hoe andao hifampiantso
			await pc.setRemoteDescription(new RTCSessionDescription(payload));
			const answer = await pc.createAnswer(); // mi-creer SDP vaovao hamaliana anle SDP anle mpandefa
			
			// soloina an'imy ndray ny SDP actuel de avy eo a=retour a l'envoyeur
			await pc.setLocalDescription(answer);
			ws.send(currentTarget + "|answer|" + JSON.stringify(answer));
			setStatus("Antso voaray");
		}
		else if (type === "answer") {
			// tsy mahazo answer raha tsy avy nanao offre
			// mifanao echange de SDP ny mpandefa sy ny mpandray
			await pc.setRemoteDescription(new RTCSessionDescription(payload));
			setStatus("Eo am-piantsoana...");
		}
		else if (type === "ice") {
			// ICE: mitest amle reseau hoe aiza amreto no afaka anaovana pipe UDP p2p ka ze mamaly voalohany no candidat raisina
			try {
				await pc.addIceCandidate(new RTCIceCandidate(payload));
			} catch (e) {
				console.warn("Erreur ICE :", e);
			}
		}
		else if (type === "hangup") {
			hangup();
		}
	};
}

function initPeerConnection() {
	// hanao connection Peer to Peer (p2p)
	pc = new RTCPeerConnection({
		// manontany an google hoe aiza ny ip public (ip an router) misy anle serveur
		iceServers: [{ urls: "stun:stun.l.google.com:19302" }]
	});

	// rehefa misy candidat namaly hoe "aty afaka hanaovana pipe"
	pc.onicecandidate = (event) => {
		if (event.candidate) {
			ws.send(currentTarget + "|ice|" + JSON.stringify(event.candidate));
		}
	};

	// mi track anle flux video sy audio de aseho am balise ho an le apareil avy any ivelany
	pc.ontrack = (event) => {
		document.getElementById("remoteVideo").srcObject = event.streams[0];
	};

	// isaky ny miova ny etat ed connexion
	pc.onconnectionstatechange = () => {
		setStatus("Fifandraisana : " + pc.connectionState);
	};
}

// miantso
async function startCall() {
	try {
		// maka ny flux local
		localStream = await navigator.mediaDevices.getUserMedia({ video: true, audio: true });
		document.getElementById("localVideo").srcObject = localStream;

		localStream.getTracks().forEach(track => pc.addTrack(track, localStream));

		// manambotra offre hoe zah te hiantso an current target
		const offer = await pc.createOffer();
		await pc.setLocalDescription(offer);
		ws.send(currentTarget + "|offer|" + JSON.stringify(offer));

		document.getElementById("callButton").disabled = true;
		document.getElementById("hangupButton").disabled = false;
		setStatus("Eo am-piantsoana...");
	} catch (err) {
		setStatus("Erreur camera : " + err.message);
	}
}

// tapahina ny antso
function hangup() {
	// rehefa manapaka de tsy mila mandefa SDP tsony fa objet JSON vide
	try { ws.send(currentTarget + "|hangup|{}"); } catch (e) {}
	// tapahana ny flux local rehetra
	if (localStream) {
		localStream.getTracks().forEach(track => track.stop());
		localStream = null;
	}
	// tapahina ny connexion
	if (pc) {
		pc.close();
		pc = null;
	}
	document.getElementById("localVideo").srcObject = null;
	document.getElementById("remoteVideo").srcObject = null;
	document.getElementById("callButton").disabled = false;
	document.getElementById("hangupButton").disabled = true;
	setStatus("Tapitra ny antso");
}

// rehefa misokatra ila y fenetre Appel.jsp de atomboka ny WebSocket sy p2p
window.onload = () => {
	connectWebSocket();
	initPeerConnection();

	document.getElementById("callButton").onclick = startCall;
	document.getElementById("hangupButton").onclick = hangup;
};