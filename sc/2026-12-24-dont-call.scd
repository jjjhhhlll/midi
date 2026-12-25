(
s.options.memSize = 4096 * 8;
s.reboot;
)

(
SynthDef(\bell, {
	var snd, trigger, striker, gate, freq, strength, decay, amp;

	gate = \gate.kr(1);
	freq = \freq.kr(30);
	strength = \strength.kr(1);
	decay = \decay.kr(3);
	amp = \amp.kr(1);

	trigger = Impulse.ar(14) * gate;
	striker = WhiteNoise.ar(Env.perc(0.0000001, 0.01).ar);
	snd = Klank.ar(`[
		[ 0.501, 1, 0.7, 2.002, 3, 9.6, 2.49, 11, 2.571, 3.05, 6.242, 12.49, 13, 16, 24],
		[ 0.002, 0.02, 0.001, 0.008, 0.02, 0.004, 0.02, 0.04, 0.02, 0.005, 0.05, 0.02, 0.03, 0.04],
		[ 1.2, 0.9, 0.25, 0.14, 0.07].stutter(3)
	], trigger, freq, 0, decay);

	snd = Pan2.ar(snd * amp, 0);
	Out.ar(\out.kr(0), snd);
}).add;

SynthDef(\bellFx, {
	var sndIn = In.ar(\in.kr(0), 2);

	var snd = sndIn;
	snd = CombC.ar(snd, 0.00077, 0.00077, 0.1);
	snd = CombC.ar(snd, 0.00088, 0.00088, 0.1);
	snd = BPF.ar(snd, [ 1243, 287, 431], 1/12).sum;
	snd = snd.clip2(0.3);

	ReplaceOut.ar(\out.kr(0), XFade2.ar(sndIn, snd, \mix.kr(0)));

}).add;
)

(
SynthDef(\kick, {
	var snd, velocity;

	velocity = \velocity.kr(0.5);

	snd = SinOsc.ar(60) + SinOsc.ar(63);

	snd = BLowShelf.ar(snd, 120, 1.0, 5*velocity);
	snd = snd * Env.perc(0.015, [0.8, 0.3] * velocity, curve: -2).ar;


	snd = snd + ((BPF.ar(Hasher.ar(Sweep.ar), 3234, 0.5)) * Env.perc(0, 0.015).ar);
	snd = snd + ((BPF.ar(Hasher.ar(Sweep.ar), 2234, 0.5)) * Env.perc(0, 0.01, 0.02).delay(0.1).ar);

	snd = snd * velocity;
	snd = snd * -7.dbamp;
	snd = snd * Env.perc(0, 0.4).ar(Done.freeSelf);

	Out.ar(\out.kr(0), snd);
}).add;


SynthDef(\click, {
	var snd;


	snd = SinOsc.ar(\freq.kr(0), pi/2);

	snd = snd.tanh * \velocity.kr(0.5);
	snd = snd * -18.dbamp;
	snd = snd * Env.perc(0, 0.1, 1, -8).ar;
	snd = snd * Env.perc(0, 0.4).ar(Done.freeSelf);

	snd = snd + GVerb.ar(snd * -18.dbamp, 10, 0.2);
	snd = RHPF.ar(snd, 100, MouseX.kr(0.1, 1.0, 0.5));
	snd = Pan2.ar(snd, \pan.kr(-0.7));
	Out.ar(\out.kr(0), snd);
}).add;

SynthDef(\snare, {
	var snd, velocity;
	velocity = \velocity.kr(0.5);

	snd = SinOsc.ar(330 * XLine.ar(1.1, 1, 0.002) * [1, 2.4, 7.8]);
	snd = snd * Env.perc(0.01, [0.08, 0.04, 0.01] * velocity, curve: -7).ar;
	snd = snd * [0, -5, -10].dbamp;
	snd = snd.sum;
	snd = snd * -15.dbamp;
	snd = snd + (SinOsc.ar(XLine.ar(3500, 200, 0.02)) * Env.perc(0.001, 0.05).ar);
	snd = snd + (SinOsc.ar(XLine.ar(6300, 100, 0.02)) * Env.perc(0.001, 0.02).ar * -10.dbamp);
	snd = snd + (BPF.ar(WhiteNoise.ar, 2234, 0.2) * Env.perc(0.02, 0.11).ar * 5.dbamp);
	snd = snd + (BPF.ar(WhiteNoise.ar, 3234, 0.2) * Env.perc(0.01, 0.08).delay(0.02).ar * 5.dbamp);
	snd = snd + (BPF.ar(WhiteNoise.ar, 4234, 0.4) * Env.perc(0.001, 0.05).ar * 1.dbamp);
	snd = snd * velocity;
	snd = snd.tanh;
	snd = LeakDC.ar(snd);

	snd = snd + LPF.ar(HPF.ar(DelayC.ar(snd * -29.dbamp, 0.2, [30e-3, 45e-3]), 100), 1000);

	snd = snd + GVerb.ar(snd * -21.dbamp, 60, 0.65);
	snd = snd * Env.linen(0.0, 1.5, 0.01).ar(Done.freeSelf);
	snd = snd * -5.dbamp;

	Out.ar(\out.kr(0), snd);
}).add;

SynthDef(\cowbell, {
	var snd, velocity;
	velocity = \velocity.kr(1.0);

	snd = SinOsc.ar(1665 * [1, 1.6] * XLine.ar(2, 1, 0.003));
	snd = snd.sum;
	snd = snd * Env.perc(0.001, 0.03).ar;
	snd = LPF.ar(snd, velocity.linexp(0, 1, 3200, 16e3));
	snd = snd * velocity;
	snd = Pan2.ar(snd, 0.5);
	snd = snd * Env.linen(0.0, 0.5, 0.01).ar(Done.freeSelf);
	Out.ar(\out.kr(0), snd);
}).add;

SynthDef(\clap, {
	var snd, velocity;
	velocity = \velocity.kr(1.0);
	snd = WhiteNoise.ar;
	snd = BPF.ar(snd, 1530, 0.3) * 15.dbamp;
	snd = snd * Env([0, 1, 0.1, 1, 0.1, 1, 0], [ 0.001, 0.01, 0.001, 0.01, 0.001, 0.06], curve: -4).ar;
	snd = Pan2.ar(snd, 0.3);
	snd = snd + LPF.ar(HPF.ar(DelayC.ar(snd * -31.dbamp, 0.2, [30e-3, 45e-3]), 200), 1000);
	snd = snd * Env.linen(0.0, 0.5, 0.01).ar(Done.freeSelf);
	Out.ar(\out.kr(0), snd);
}).add;

SynthDef(\hat, {
	var snd, velocity;
	velocity = \velocity.kr(1.0);

	snd = Pulse.ar(40 * [1, 2.3, 3.4, 4.5, 6.7, 7.8]);
	snd = snd.sum;
	snd = snd + PinkNoise.ar;
	snd = snd * Env.perc(0.01, 0.05).ar;
	snd = BPF.ar(snd, [10234, 7234, 6824], 0.1) * 13.dbamp;
	snd = snd.sum;
	3.do {
		snd = HPF.ar(snd, 3e3);
	};
	snd = snd + (SinOsc.ar(XLine.ar(10300, 3000, 0.01)) * Env.perc(0.001, 0.01).ar * -7.dbamp);
	snd = snd * velocity;
	snd = Pan2.ar(snd, -0.5);
	snd = snd * Env.linen(0.0, 0.5, 0.01).ar(Done.freeSelf);
	Out.ar(\out.kr(0), snd);
}).add;

SynthDef(\sub, {
	var snd, duration;
	duration = \duration.kr(3.0);

	snd = SinOsc.ar(\freq.kr(100));
	snd = snd * \freq.kr(100).explin(50, 100, 0, -5).dbamp;
	snd = snd ! 2;
	snd = snd * -5.dbamp;
	snd = snd * Env.perc(0.001, 5.0).ar;
	snd = snd * 5.dbamp;
	snd = snd.tanh + HPF.ar((snd * LFNoise2.ar(5).linlin(0, 1, 15, 25)).tanh * -20.dbamp, 1000);
	snd = snd * Env.linen(0.0, duration, 0.2, curve: -4).ar(Done.freeSelf);
	snd = snd * -10.dbamp;
	Out.ar(\out.kr(0), snd);
}).add;

SynthDef(\lead, {
	var snd;
	var glide = \glide.kr(0.06);
	var freq = \freq.kr(440).lag(glide);

	var vibrato = SinOsc.kr(\vibRate.kr(5.2)) * \vibDepth.kr(0.012) * Env.linen(0.35, 10, 0.1).ar;
	freq = freq * (1 + vibrato);
	snd = SinOsc.ar(freq);
	snd = (snd + SinOsc.ar(freq * 2) * 0.08) * Env.adsr(0.08, 0.25, 0.85, 0.6).ar(doneAction: Done.freeSelf, gate: \gate.kr(1));

	snd = snd + CombC.ar(snd, 0.5, 0.1, 1.4) * 0.25;
	snd = snd * \amp.kr(1.0).lag(glide) * -3.dbamp;
	snd = Pan2.ar(snd, 0);
	Out.ar(\out.kr(0), snd);
}).add;

)


Synth(\snare);
Synth(\click, [freq: 0]);
Synth(\kick, [velocity:0.7])
Synth(\bell, [freq: 300]);
Synth(\sub, [freq: 23.midicps, duration: 0.5 ]);

l = Synth(\lead, [freq: 440]);
l.set(\glide, 1.0);
l.set(\freq, 220);
l.set(\freq, 440);
l.set(\gate, 0);

(
var s, beat, tatum, tatum6, play, wait, playDrums;
var probabilityMap;
s = Server.default;

beat = 60/120;
tatum = beat / 4;
tatum6 = beat / 6;

probabilityMap = Dictionary[
	\kick ->    "9... .... .... .... 9... .... 1..1 ....",
	\snare ->   ".... .... 9... .... .... 1.12 9... ....",
	\click ->   ".8.8 ...8 ..8. ...8 .8.. .8.. .... 1138",
	\cowbell -> ".... .... .... .57. ...9 .... .... .27.",
	\clap ->    ".... .2.. .... .... .... .... .... ....",
	\hat ->     "..6. .... ..6. .... ..6. ...6 ..6. ....",
];

play = { |synthDef, duration, args = #[]|
	s.bind { Synth(synthDef, args ++ [duration: duration * beat]); };
	(duration * beat).wait;
};

wait = { |duration|
	(duration * beat).wait;
};

playDrums = { |randomness|
	probabilityMap.keysDo { |synthDef|
		fork {
			probabilityMap[synthDef].do { |pattern|

				pattern.do { |char|
					var velocity;
					if (char != $ ) {
						if ("0123456789".contains(char)) {
							velocity = char.asString.asInteger / 9;
							if ((1.0.rand - randomness) <= velocity) {
								s.bind { Synth(synthDef, [velocity: velocity]); };
							}
						};
						tatum.wait;
					};
				};
			};


		};
	};
	(beat * 8).wait;
};

Routine({
	2.do {
		fork {
			var lead;
			s.bind {
				lead = Synth(\lead, [freq: 64.midicps, glide: tatum*2]);
			};
			(tatum * 3).wait;
			s.bind { lead.set(\freq, 83.midicps) };
			(tatum * 6).wait;
			s.bind { lead.set(\gate, 0) };
			(tatum * 7).wait;

			s.bind {
				lead = Synth(\lead, [freq: 64.midicps, glide: tatum*8]);
			};
			(tatum * 3).wait;
			s.bind { lead.set(\freq, 82.midicps) };
			(tatum * 6).wait;
			s.bind { lead.set(\gate, 0) };
			(tatum * 7).wait;
		};
		fork {
			play.(\sub, tatum6 * 9, [ freq: 23.midicps ]);
			play.(\sub, tatum6 * 9, [ freq: 28.midicps ]);
			wait.(tatum6 * 9);
			play.(\sub, tatum6 * 9, [ freq: 28.midicps ]);
			wait.(tatum6 * 12);

			play.(\sub, tatum6 * 9, [ freq: 28.midicps ]);
			wait.(tatum6 * 9);
			play.(\sub, tatum6 * 9, [ freq: 28.midicps ]);
			wait.(tatum6 * 9);
			play.(\sub, tatum6 * 9, [ freq: 28.midicps ]);
			wait.(tatum6 * 3);
		};
		playDrums.(6);

		fork {
			var lead;
			s.bind {
				lead = Synth(\lead, [freq: 64.midicps, glide: tatum*2]);
			};
			(tatum * 3).wait;
			s.bind { lead.set(\freq, 79.midicps) };
			(tatum * 6).wait;
			s.bind { lead.set(\gate, 0) };
			(tatum * 7).wait;

			s.bind {
				lead = Synth(\lead, [freq: 64.midicps, glide: tatum*2]);
			};
			(tatum * 3).wait;
			s.bind { lead.set(\freq, 75.midicps) };
			(tatum * 6).wait;
			s.bind { lead.set(\gate, 0) };
			(tatum * 7).wait;
		};
		fork {
			play.(\sub, tatum6 * 9, [ freq: 28.midicps ]);
			play.(\sub, tatum6 * 9, [ freq: 31.midicps ]);
			wait.(tatum6 * 9);
			play.(\sub, tatum6 * 9, [ freq: 31.midicps ]);
			wait.(tatum6 * 12);

			play.(\sub, tatum6 * 9, [ freq: 31.midicps ]);
			wait.(tatum6 * 9);
			play.(\sub, tatum6 * 9, [ freq: 31.midicps ]);
			wait.(tatum6 * 9);
			play.(\sub, tatum6 * 9, [ freq: 30.midicps ]);
			wait.(tatum6 * 3);
		};
		playDrums.(4);

		fork {
			var lead;
			s.bind {
				lead = Synth(\lead, [freq: 63.midicps, glide: tatum*10]);
			};
			(tatum * 3).wait;
			s.bind { lead.set(\freq, 78.midicps) };
			(tatum * 6).wait;
			s.bind { lead.set(\gate, 0) };
			(tatum * 7).wait;

			s.bind {
				lead = Synth(\lead, [freq: 62.midicps, glide: tatum*2]);
			};
			(tatum * 3).wait;
			s.bind { lead.set(\freq, 79.midicps) };
			(tatum * 6).wait;
			s.bind { lead.set(\gate, 0) };
			(tatum * 7).wait;
		};
		fork {
			play.(\sub, tatum6 * 9, [ freq: 31.midicps ]);
			play.(\sub, tatum6 * 9, [ freq: 30.midicps ]);
			wait.(tatum6 * 9);
			play.(\sub, tatum6 * 9, [ freq: 30.midicps ]);
			wait.(tatum6 * 12);

			play.(\sub, tatum6 * 9, [ freq: 34.midicps ]);
			wait.(tatum6 * 9);
			play.(\sub, tatum6 * 9, [ freq: 36.midicps ]);
			wait.(tatum6 * 9);
			play.(\sub, tatum6 * 9, [ freq: 35.midicps ]);
			wait.(tatum6 * 3);
		};
		playDrums.(3);

		fork {
			var lead;
			s.bind {
				lead = Synth(\lead, [freq: 64.midicps, glide: tatum*7]);
			};
			(tatum * 3).wait;
			s.bind { lead.set(\freq, 82.midicps, \glide, tatum) };
			(tatum * 6).wait;
			s.bind { lead.set(\freq, 83.midicps) };
			(tatum * 6).wait;
			s.bind { lead.set(\gate, 0) };
			tatum.wait;

			s.bind {
				lead = Synth(\lead, [freq: 81.midicps, glide: tatum*5]);
			};
			(tatum * 9).wait;
			s.bind { lead.set(\freq, 51.midicps) };
			(tatum * 6).wait;
			s.bind { lead.set(\gate, 0) };

		};
		fork {
			play.(\sub, tatum6 * 9, [ freq: 29.midicps ]);
			play.(\sub, tatum6 * 9, [ freq: 28.midicps ]);
			wait.(tatum6 * 9);
			play.(\sub, tatum6 * 9, [ freq: 28.midicps ]);
			wait.(tatum6 * 12);

			play.(\sub, beat*2, [ freq: 29.midicps ]);
			play.(\sub, beat*2, [ freq: 28.midicps ]);
			play.(\sub, beat*2, [ freq: 36.midicps ]);
			play.(\sub, beat*2, [ freq: 35.midicps ]);

		};
		playDrums.(2);
	};
}).play;
)

