(
SynthDef(\drone, {
	var snd, freq, beatRate, humLevel, staticLevel, drive, amp;

	freq = \freq.kr(55);
	beatRate = \beatRate.kr(0.55);
	humLevel = \humLevel.kr(0.4);
	staticLevel = \staticLevel.kr(0.06);
	drive = \drive.kr(4.5);
	amp = \amp.kr(0.5);


	snd = SinOsc.ar(freq);
	snd = snd + (SinOsc.ar(freq + LFNoise1.kr(0.1).range(beatRate * 0.8, beatRate * 1.2))) * 0.85;

	snd = snd + ((LPF.ar((SinOsc.ar(60) * 0.6) + (Pulse.ar(120, 0.2) * 0.4), 350)) * humLevel);
	snd = snd + (HPF.ar(Dust2.ar(1.5), 2500) * 0.08);



	snd = snd + (HPF.ar(Crackle.ar(1.92, 0.5) + PinkNoise.ar(0.5), 4500) * staticLevel);

	snd = BLowShelf.ar(snd, 123, 0.9, -3);
	snd = BHiShelf.ar(snd, 2093, 1.0, -3);



	snd = (snd * drive).tanh.fold2;

	snd = BLowShelf.ar(snd, 123, 0.9, 2);
	snd = BHiShelf.ar(snd, 2093, 1.0, 7);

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

x = Synth(\drone, [ freq: 59, beatRate: 0.4, drive: 100, amp: 0.6]);

x.set(\freq, 113, \beatRate, 10.8, \drive, 6, \humLevel, 0.7, \staticLevel, 0.8, \amp, 0.7);