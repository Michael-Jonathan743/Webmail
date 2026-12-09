let pc;
let localStream;
let ws;

const MY_USER = window.MY_USER;
const TARGET_USER = window.TARGET_USER;
let currentTarget = TARGET_USER;
const WS_URL = "ws://" + window.SERVER_IP + ":8080/Webmail/signal";

function setStatus(msg) {
	document.getElementById("status").innerText = "Toe-javatra : " + msg;
}

function connectWebSocket() {
	ws = new WebSocket(WS_URL + "?user=" + MY_USER);

	ws.onopen = () => {
		setStatus("Tafirahy am serveur (" + MY_USER + ")");
		
		if (window.AUTO_ANSWER) {
			startCall();
		}
	};

	ws.onmessage = async (event) => {
		const data = event.data;
		
		const firstPipe = data.indexOf("|");
		if (firstPipe === -1) return;
		const sender = data.substring(0, firstPipe);

		if (sender === "error") {
			setStatus("Erreur : Tsy connecte ilay olona.");
			return;
		}

		const rest = data.substring(firstPipe + 1);
		const secondPipe = rest.indexOf("|");
		if (secondPipe === -1) return;
		const type = rest.substring(0, secondPipe);
		
		const payload = JSON.parse(rest.substring(secondPipe + 1));

		if (type === "offer") {
			currentTarget = sender;
			setStatus("Antso avy amin'i " + sender + "...");
			
			await pc.setRemoteDescription(new RTCSessionDescription(payload));
			const answer = await pc.createAnswer();
			
			await pc.setLocalDescription(answer);
			ws.send(currentTarget + "|answer|" + JSON.stringify(answer));
			setStatus("Antso voaray");
		}
		else if (type === "answer") {
			await pc.setRemoteDescription(new RTCSessionDescription(payload));
			setStatus("Eo am-piantsoana...");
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
		iceServers: [{ urls: "stun:stun.l.google.com:19302" }]
	});

	pc.onicecandidate = (event) => {
		if (event.candidate) {
			ws.send(currentTarget + "|ice|" + JSON.stringify(event.candidate));
		}
	};

	pc.ontrack = (event) => {
		document.getElementById("remoteVideo").srcObject = event.streams[0];
	};

	pc.onconnectionstatechange = () => {
		setStatus("Fifandraisana : " + pc.connectionState);
	};
}

async function startCall() {
	try {
		localStream = await navigator.mediaDevices.getUserMedia({ video: true, audio: true });
		document.getElementById("localVideo").srcObject = localStream;

		localStream.getTracks().forEach(track => pc.addTrack(track, localStream));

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