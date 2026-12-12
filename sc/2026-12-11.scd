(
SynthDef(\drone, {
	var snd, freq, beatRate, humLevel, staticLevel, drive, amp;


	beatRate = \beatRate.kr(0.55).lag(16);
	freq = \freq.kr(55).lag(beatRate * 60);
	humLevel = \humLevel.kr(0.4).lag(beatRate * 60);
	staticLevel = \staticLevel.kr(0.06).lag(beatRate * 60);
	drive = \drive.kr(4.5).lag(beatRate * 60);
	amp = \amp.kr(0.5).lag(beatRate * 60);


	snd = SinOsc.ar(freq);
	snd = snd + (SinOsc.ar(freq + LFNoise1.kr(0.1).range(beatRate * 0.8, beatRate * 1.2))) * 0.85;

	snd = snd + ((LPF.ar((SinOsc.ar(60) * 0.6) + (Pulse.ar(120, 0.2) * 0.4), 350)) * humLevel);
	snd = snd + (HPF.ar(Dust2.ar(1.5), 2500) * 0.08);



	snd = snd + (HPF.ar(Crackle.ar(1.92, 0.5) + PinkNoise.ar(0.5), 4500) * staticLevel);

	//snd = BLowShelf.ar(snd, 123, 0.9, -3);
	//snd = BHiShelf.ar(snd, 2093, 1.0, -3);



	snd = (snd * drive).tanh;

	//snd = BLowShelf.ar(snd, 123, 0.9, 2);
	//snd = BHiShelf.ar(snd, 2093, 1.0, 7);

	snd = LeakDC.ar(snd);

	snd = [
		snd + (HPF.ar(snd, 180) * LFNoise2.kr(0.2).range(-0.15, 0.15)),
		snd - (HPF.ar(snd, 180) * LFNoise2.kr(0.2).range(-0.15, 0.15))
	];


	snd = snd * amp;

	snd = Limiter.ar(snd, 0.9);
	Out.ar(\out.kr(0), snd);
}).add;
)

~drone = Synth(\drone, [ freq: 55, beatRate: 55, humLevel: 0.9, staticLevel: 0.3, drive: 1, amp: 0.4]);

(


Tdef(\section1, {
	var bpm, beat;
	bpm = 30;
	beat = bpm / 60;

	"13".postln;
	~drone.set(\freq, 221, \beatRate, 20.1, \humLevel, 0.2, \staticLevel, 0.2, \drive, 1, \amp, 0.2);
	(beat * 40).wait;

	"12".postln;
	~drone.set(\freq, 123, \beatRate, 0.51, \humLevel, 0.99, \staticLevel, 0.99, \drive, 21, \amp, 0.65);
	(beat * 30).wait;

	"11".postln;
	~drone.set(\freq, 60, \beatRate, 10.1, \humLevel, 0.1, \staticLevel, 1.1, \drive, 11, \amp, 0.4);
	(beat * 30).wait;

	"10".postln;
	~drone.set(\freq, 29, \beatRate, 9.1, \humLevel, 0.6, \staticLevel, 0.3, \drive, 30, \amp, 0.4);
	(beat * 30).wait;

	"9".postln;
	~drone.set(\freq, 26, \beatRate, 8.89, \humLevel, 1.3, \staticLevel, 0.0001, \drive, 23, \amp, 0.5);
	(beat * 30).wait;

	"8".postln;
	~drone.set(\freq, 51, \beatRate, 0.53, \humLevel, 0.3, \staticLevel, 0.2, \drive, 10, \amp, 0.8);
	(beat * 30).wait;

	"7".postln;
	~drone.set(\freq, 59, \beatRate, 1.53, \humLevel, 0.3, \staticLevel, 0.2, \drive, 10, \amp, 0.8);
	(beat * 30).wait;

	"6".postln;
	~drone.set(\freq, 61, \beatRate, 3.2, \humLevel, 0.1, \staticLevel, 0.2, \drive, 4, \amp, 0.5);
	(beat * 30).wait;

	"5".postln;
	~drone.set(\freq, 61.3, \humLevel, 0.2, \staticLevel, 0.4, \drive, 3, \amp, 0.7);
	(beat * 30).wait;

	"4".postln;
	~drone.set(\freq, 60, \beatRate, 7.3, \humLevel, 0.7, \staticLevel, 0.6, \drive, 5, \amp, 0.6);
	(beat * 40).wait;

	"3".postln;
	~drone.set(\freq, 61, \humLevel, 0.2, \staticLevel, 0.4, \drive, 3, \amp, 0.7);
	(beat * 30).wait;

	"2".postln;
	~drone.set(\freq, 55, \beatRate, 0.55, \humLevel, 0.7, \staticLevel, 0.8, \drive, 8, \amp, 0.7);
	(beat * 40).wait;

	"1".postln;
	~drone.set(\freq, 111, \beatRate, 5.1, \humLevel, 0.1, \staticLevel, 0.6, \drive, 20, \amp, 0.6);
	(beat * 30).wait;

	"0".postln;
	~drone.set(\freq, 123, \beatRate, 0.51, \humLevel, 0.99, \staticLevel, 0.99, \drive, 21, \amp, 0.65);
	(beat * 30).wait;




}).play;
)

	~drone.set(\freq, 123, \beatRate, 0.51, \humLevel, 0.2, \staticLevel, 0, \drive, 1, \amp, 0);

Tdef(\section1).stop;
