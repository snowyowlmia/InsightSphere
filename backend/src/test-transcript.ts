import { getTranscript, getVideoInfo } from './services/transcript';

async function testTranscript() {
  console.log('🧪 Testing YouTube Transcript Service\n');

  // Test videos
  const testVideos = [
    {
      name: 'English video (Lex Fridman)',
      url: 'https://www.youtube.com/watch?v=L_Guz73e6fw',
    },
    {
      name: 'Chinese video (李永乐老师)',
      url: 'https://www.youtube.com/watch?v=Kogk_Wc01Kw',
    },
  ];

  for (const video of testVideos) {
    console.log(`\n${'='.repeat(60)}`);
    console.log(`📺 Testing: ${video.name}`);
    console.log(`🔗 URL: ${video.url}`);
    console.log(`${'='.repeat(60)}\n`);

    try {
      const result = await getTranscript(video.url);

      console.log('\n✅ SUCCESS!');
      console.log(`📝 Source: ${result.source}`);
      console.log(`🌍 Language: ${result.language}`);
      console.log(`💰 Cost: $${result.cost.toFixed(4)}`);
      console.log(`📊 Transcript length: ${result.text.length} characters`);
      console.log(`\n📄 First 500 characters:\n${result.text.substring(0, 500)}...\n`);
    } catch (error: any) {
      console.error('\n❌ ERROR:', error.message);
    }
  }

  console.log(`\n${'='.repeat(60)}`);
  console.log('🎉 Test complete!');
  console.log(`${'='.repeat(60)}\n`);
}

// Run the test
testTranscript()
  .then(() => {
    console.log('✅ All tests completed');
    process.exit(0);
  })
  .catch((error) => {
    console.error('❌ Test failed:', error);
    process.exit(1);
  });
