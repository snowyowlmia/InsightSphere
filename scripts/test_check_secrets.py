import unittest

from check_secrets import check_path, check_text


class SecretCheckTest(unittest.TestCase):
    def test_key_patterns(self):
        cases = [
            ("OPENAI_API_KEY=" + "sk-" + "proj-" + "a" * 64, "OpenAI/Anthropic API key"),
            ("GOOGLE_CLIENT_SECRET=" + "GOCSPX-" + "x" * 28, "Google OAuth client secret"),
            ("AZURE_SPEECH_KEY=" + "a" * 84, "Azure Speech key"),
            ("PGPASSWORD" + '="local-test-secret!"', "Hardcoded database password"),
            ("GOOGLE_API_KEY=" + "AIza" + "x" * 35, "Google API key"),
        ]
        for value, kind in cases:
            with self.subTest(kind=kind):
                self.assertIn((1, kind), list(check_text(value)))

    def test_placeholders_and_env_refs(self):
        content = "\n".join([
            "OPENAI_API_KEY=<your-new-openai-api-key>",
            "GOOGLE_CLIENT_SECRET=<your-new-google-client-secret>",
            'PGPASSWORD="$DB_PASSWORD"',
            "DB_PASSWORD=<your-local-db-password>",
            "AZURE_SPEECH_KEY=your-key-here",
            "OPENAI_API_KEY=sk-xxxxx",
        ])
        self.assertEqual(list(check_text(content)), [])

    def test_secret_paths(self):
        for path in ["backend/.env", "transcript-service/.env.production", "key.p8",
                     "a/credentials.json", "a/service-account-test.json"]:
            self.assertTrue(check_path(path))
        self.assertIsNone(check_path("backend/.env.example"))


if __name__ == "__main__":
    unittest.main()
