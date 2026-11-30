let pc;
let localStream;
let ws;

const MY_USER = "jonathan";
const TARGET_USER = "mialy";
let currentTarget = TARGET_USER;
const WS_URL = "ws://" + window.location.host + "/Webmail/signal";

function setStatus(msg) {
	document.getElementById("status").innerText = "Statut : " + msg;
}

function connectWebSocket() {
	ws = new WebSocket(WS_URL + "?user=" + MY_USER);

	ws.onopen = () => {
		setStatus("Connecte au serveur de signalisation");
		console.log("WebSocket ouvert");
	};

	ws.onerror = (e) => {
		setStatus("Erreur WebSocket : " + e.message);
		console.error(e);
	};

	ws.onclose = () => {
		setStatus("Deconnecte du serveur");
	};

	ws.onmessage = async (event) => {
		const data = event.data;
		const firstPipe = data.indexOf("|");
		if (firstPipe === -1) return;
		const sender = data.substring(0, firstPipe);
		
		if (sender === "error") {
			log("Erreur serveur : " + data);
		}


		const rest = data.substring(firstPipe + 1);
		const secondPipe = rest.indexOf("|");
		if (secondPipe === -1) return;
		const type = rest.substring(0, secondPipe);
		const payload = JSON.parse(rest.substring(secondPipe + 1));

		console.log("De :", sender, "| Type :", type);

		if (type === "offer") {
			currentTarget = sender;
			setStatus("Antso miditra de " + sender + "...");
			await pc.setRemoteDescription(new RTCSessionDescription(payload));
			const answer = await pc.createAnswer();
			await pc.setLocalDescription(answer);
			ws.send(currentTarget + "|answer|" + JSON.stringify(answer));
			setStatus("Antso voaray");
		}
		else if (type === "answer") {
			await pc.setRemoteDescription(new RTCSessionDescription(payload));
			setStatus("Eo am-piantsohana");
		}
		else if (type === "ice") {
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
	pc = new RTCPeerConnection({
		iceServers: [
			{ urls: "stun:stun.l.google.com:19302" }
		]
	});

	pc.onicecandidate = (event) => {
		if (event.candidate) {
			// On envoie nos candidats à notre interlocuteur actuel
			ws.send(currentTarget + "|ice|" + JSON.stringify(event.candidate));
		}
	};

	pc.ontrack = (event) => {
		console.log("Flux distant recu");
		document.getElementById("remoteVideo").srcObject = event.streams[0];
	};

	pc.onconnectionstatechange = () => {
		console.log("Toe-pifandraisana :", pc.connectionState);
		setStatus("Connexion : " + pc.connectionState);
	};
}

async function startCall() {
	try {
		localStream = await navigator.mediaDevices.getUserMedia({
			video: true,
			audio: true
		});
		document.getElementById("localVideo").srcObject = localStream;

		localStream.getTracks().forEach(track => pc.addTrack(track, localStream));

		const offer = await pc.createOffer();
		await pc.setLocalDescription(offer);
		ws.send(currentTarget + "|offer|" + JSON.stringify(offer));

		document.getElementById("callButton").disabled = true;
		document.getElementById("hangupButton").disabled = false;
		setStatus("Eo am-piantsoana...");
	} catch (err) {
		setStatus("Erreur : " + err.message);
		console.error(err);
	}
}

function hangup() {
	try {
		ws.send(currentTarget + "|hangup|{}");
	}
	catch (e) {}

	if (localStream) {
		localStream.getTracks().forEach(track => track.stop());
		localStream = null;
	}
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

window.onload = () => {
	connectWebSocket();
	initPeerConnection();

	document.getElementById("callButton").onclick = startCall;
	document.getElementById("hangupButton").onclick = hangup;
};