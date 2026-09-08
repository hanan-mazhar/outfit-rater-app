enum StylistTone { warmStylist, playful, clinical }

extension StylistToneLabel on StylistTone {
  String get label {
    switch (this) {
      case StylistTone.warmStylist:
        return 'Warm stylist';
      case StylistTone.playful:
        return 'Playful';
      case StylistTone.clinical:
        return 'Clinical';
    }
  }
}

/// The copy for one tone — verdict headline, stylist critique, the single
/// actionable change, and the short descriptor tags. Values are ported
/// verbatim from the original design spec's `TONES` map.
class ToneCopy {
  final String verdict;
  final String critique;
  final String oneChange;
  final List<String> tags;

  const ToneCopy({
    required this.verdict,
    required this.critique,
    required this.oneChange,
    required this.tags,
  });
}

const Map<StylistTone, ToneCopy> kToneCopy = {
  StylistTone.warmStylist: ToneCopy(
    verdict: 'Confident and easy — this one works.',
    critique:
        'The olive knit against the ecru trouser is a soft-contrast pairing that reads expensive without trying. '
        'Your silhouette is doing the work: relaxed on top, clean through the leg.',
    oneChange: 'Cuff the trouser once — the hem breaks twice on the shoe and shortens the leg line.',
    tags: ['soft contrast', 'relaxed top', 'autumn palette', 'reads expensive'],
  ),
  StylistTone.playful: ToneCopy(
    verdict: 'Okay, you understood the assignment.',
    critique:
        "Olive on ecru is a cheat code and you found it. Top's relaxed, leg's clean, nothing is fighting for "
        'attention — which is exactly why it looks effortless.',
    oneChange: 'One cuff on the trouser. The double hem break is the only thing giving away that you tried.',
    tags: ['cheat code', 'effortless', 'no notes (almost)', 'autumn'],
  ),
  StylistTone.clinical: ToneCopy(
    verdict: 'Balanced proportions, coherent palette.',
    critique:
        'Low-contrast analogous palette (olive / ecru) with a relaxed-to-straight silhouette. Colour harmony and '
        'fit are the strongest inputs; hem length is the weakest.',
    oneChange: 'Single cuff on the trouser to remove the double hem break and extend the visible leg line.',
    tags: ['analogous palette', 'low contrast', 'relaxed fit', 'seasonal match'],
  ),
};
