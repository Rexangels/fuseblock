"""Check the edit timeline without encoding media or using private inputs."""
import unittest
from unittest.mock import patch
from pathlib import Path
import campaign as c


class Timeline(unittest.TestCase):
    def test_recipes(self):
        cuts = {}
        def capture(label, shots, cards, track, folder):
            cuts[label] = (shots, cards)
        with patch.object(c, 'overlay_art'), patch.object(c, 'render_cut', capture):
            c.edits(Path('.'), 'music', Path('gameplay.mp4'))
        self.assertEqual(set(cuts), {'Macro', 'Board', 'Impact', 'Studio-Notes-Fever'})
        limits = {'A': 90, 'B': 90, 'middle': 150, 'end': 150, 'gameplay': 165}
        for label, (shots, cards) in cuts.items():
            expected = 240 if label == 'Studio-Notes-Fever' else 390
            self.assertEqual(sum(s[3] for s in shots), expected)
            for source, start, end, length, _ in shots:
                self.assertTrue(0 <= start < end <= limits[source.stem] and length > 0)
            for _, start, end in cards:
                self.assertTrue(0 <= start < end <= expected)
        self.assertEqual(cuts['Macro'][0][1:], cuts['Board'][0][1:])
        impact = cuts['Impact'][0]
        self.assertEqual(impact[-1][2], 150)
        self.assertEqual((impact[0][0].stem, impact[0][1]), ('end', 0))
        self.assertTrue(any(s[-1] for s in impact))


if __name__ == '__main__':
    unittest.main()
