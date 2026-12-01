// working through https://www.youtube.com/watch?v=xloVprWaz4g&list=PLELlGNnfZwb24FQv4nWhczfj0dWvn1EzM&index=15
// synthdef patch!
(
var lfo;

lfo = { |rate|
	Select.ar(ToggleFF.ar(Dust.ar(rate)), [
		LFNoise2.ar(rate),
		TRand.ar(-1, 1, Dust.ar(rate))
	])
};

SynthDef(\drone, {
	var snd, rate, numBands;
	numBands = 10;
	rate = 3;
	snd = Saw.ar(\freq.kr(100) * [1, 2, 3]).sum;
	4.do {
		snd = RLPF.ar(snd, LFNoise2.kr(rate).linexp(-1 , 1, 100, 8000), 0.2);
		snd = (snd * 1.1).fold2;
	};
	snd = snd + HPF.ar(Splay.ar(DelayC.ar(snd, 0.1, LFNoise2.kr(3 ! 5).linlin(-1, 1, 0, 0.005))), 1000);
	snd = snd * Env.asr(0.01, 1, 0.01).ar(Done.freeSelf, \gate.kr(1));
	snd = snd * \amp.kr(5.dbamp);
	snd = Pan2.ar(snd, \pan.kr(0));
	Out.ar(\out.kr(0), snd);
}).add;

SynthDef(\drone2, {
	var snd;
	snd = { Pulse.ar(\freq.kr(440) * (LFNoise2.kr(3) * 0.3).midiratio, LFNoise2.kr(3).linlin(-1, 1, 0.1, 0.9)) } ! 10;
	snd = Splay.ar(snd) * 5.dbamp;

	snd = MoogFF.ar(snd, LFNoise0.kr(3).linexp(-1, 1, 1000, 8000), 0);
	snd = snd * Env.asr(0.3, 1, 0.3).ar(Done.freeSelf, \gate.kr(1));
	snd = snd * \amp.kr(-7.dbamp);
	Out.ar(\out.kr(0), snd);
}).add;

SynthDef(\noisy, {
	var snd, rate;
	rate = \rate.kr(3);
	snd = SinOsc.ar(lfo.(rate).linexp(-1, 1, 100, 3000)) * lfo.(rate) * 3000;
	snd = SinOsc.ar(lfo.(rate).linexp(-1, 1, 100, 3000) + snd) * lfo.(rate) * 3000;
	snd = SinOsc.ar(lfo.(rate).linexp(-1, 1, 100, 3000) + snd);
	5.do {
		snd = SelectX.ar(ToggleFF.ar(Dust.ar(rate)).lag(0.1), [
			snd,
			PitchShift.ar(snd, 0.03, [1.0, 1.1] * (2 ** lfo.(rate))) * 3.dbamp,
		]);
		snd = FreqShift.ar(snd, lfo.(rate) * 1000);
	};
	snd = BHiShelf.ar(snd, 3200, 1, -10);



	snd = snd * Env.asr(0.01, 1, 0.01).ar(Done.freeSelf, \gate.kr(1));
	snd = snd * \amp.kr(5.dbamp);
	snd = Pan2.ar(snd, \pan.kr(0));
	Out.ar(\out.kr(0), snd);
}).add;

SynthDef(\fuzz, {
	var snd, n, wet, freq;
	n = 8;
	freq = \freq.kr(440) * (LFNoise2.kr(3) * 0.1).midiratio;

	snd = (SinOsc.ar(freq * (1..n)) + (({ LFNoise2.kr(3) } ! n) * 5)).reduce(\min);
	snd = LeakDC.ar(snd);
	snd = snd + (LocalIn.ar(2) * 0.9);
	wet = snd;
	wet = DelayC.ar(wet, 0.3, [0.2, 0.25] + ({ LFNoise2.kr(3) * 2e-3 } ! 2));

	wet = BHiShelf.ar(wet, 3000, 1, -10);
	wet = BLowShelf.ar(wet, 100, 1, -10);
	LocalOut.ar(wet);
	snd = BHiShelf.ar(snd, 3000, 1, -10);
	snd = snd * Env.asr(0.01, 1, 0.01).ar(Done.freeSelf, \gate.kr(1));
	snd = snd * \amp.kr(5.dbamp);
	Out.ar(\out.kr(0), snd);
}).add;

SynthDef(\fx, {
	var snd;
	snd = In.ar(\out.kr(0), 2);
	snd = LeakDC.ar(snd);
	10.do {
		snd = BPeakEQ.ar(snd, LFNoise2.kr(3).linexp(-1, 1, 100, 4000), 0.3, LFNoise2.kr(3) * 3);
	};
	snd = BLowShelf.ar(snd, 300, 1, 10);
	snd = Limiter.ar(snd);
	ReplaceOut.ar(\out.kr(0), snd);
}).add;
)

(
var s, root;
s = Server.default;
root = 73;

Routine({
	var drone, noise, fuzz;
	s.bind { Synth.tail(nil, \fx) };

	[4, 5, 6, 7, 8, 9, 11].do { |n|
		s.bind { Synth(\drone2, [freq: root * n]) };
	};
	s.bind { drone = Synth(\drone, [freq: root]) };
	s.bind { noise = Synth(\noisy) };
	s.bind { fuzz = Synth(\fuzz) };
	Routine({
		var synth;
		s.bind { synth = Synth(\drone, [freq: root]) };
		loop {
			exprand(0.1, 5.0).wait;
			s.bind {
				drone.set(\freq, root * [0.5, 1, 2].choose);
				noise.set(\rate, exprand(0.1, 100));
				fuzz.set(\freq, root * [4, 4 * (4 / 3), 5, 6, 7, 8, 9, 11].choose * [1 / 2, 1, 2].choose);
			};
		};
	}).play;
}).play;
)