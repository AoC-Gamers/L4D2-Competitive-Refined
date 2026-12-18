"""Check the SpecHUD plugin and its localized SourceMod phrase files."""

import re
import unittest
from pathlib import Path

PLUGIN = Path(__file__).resolve().parents[1] / 'plugins/spechud'
CATALOG = 'spechud.phrases.txt'


class SpecHudTests(unittest.TestCase):
    def catalog(self, language):
        folder = PLUGIN / 'translations'
        if language != 'en':
            folder /= language
        text = (folder / CATALOG).read_text(encoding='utf-8-sig')
        phrases = {}
        for key, body in re.findall(r'^\s*"(\w+)"\s*\{\s*((?:"[^"]+"\s+"[^"]+"\s*)+)\}', text, re.M):
            self.assertNotIn(key, phrases)
            values = dict(re.findall(r'"([^"]+)"\s+"([^"]+)"', body))
            signature = values.pop('#format', '')
            self.assertEqual(set(values), {language}, key)
            self.assertCountEqual(re.findall(r'\{(\d+)(?::[^}]+)?\}', values[language]),
                                  re.findall(r'\{(\d+):', signature), (language, key))
            phrases[key] = signature
        return phrases

    def test_locales_match_the_plugin_and_base_catalog(self):
        source = '\n'.join(p.read_text() for p in (PLUGIN / 'scripting').rglob('*.sp'))
        self.assertIn('#define TRANSLATION_FILE "spechud.phrases"', source)
        self.assertIn('LoadTranslations(TRANSLATION_FILE)', source)
        base = self.catalog('en')
        used = set(re.findall(r'"((?:Notify_|Spechud_)\w+)"', source))
        self.assertTrue(used)
        self.assertFalse(used - base.keys(), used - base.keys())
        for language in ('es', 'pt', 'chi'):
            with self.subTest(language=language):
                self.assertEqual(self.catalog(language), base)
