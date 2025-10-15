import { getAnyTranscript } from './services/transcript-simple';

async function testTranscript() {
  console.log('🧪 Testing YouTube Transcript Service (Simplified)\n');

  // Test with videos that definitely have subtitles
  const testVideos = [
    {
      name: 'TED Talk (English with captions)',
      url: 'https://www.youtube.com/watch?v=8jPQjjsBbIc',  // TED Talk - Do schools kill creativity?
    },
    {
      name: 'Your custom video (if you have one)',
      url: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',  // Rick Astley - Never Gonna Give You Up
    },
  ];

  for (const video of testVideos) {
    console.log(`\n${'='.repeat(60)}`);
    console.log(`📺 Testing: ${video.name}`);
    console.log(`🔗 URL: ${video.url}`);
    console.log(`${'='.repeat(60)}\n`);

    try {
      const result = await getAnyTranscript(video.url);

      console.log('\n✅ SUCCESS!');
      console.log(`📝 Source: ${result.source}`);
      console.log(`🌍 Language: ${result.language}`);
      console.log(`💰 Cost: $${result.cost.toFixed(4)}`);
      console.log(`📊 Transcript length: ${result.text.length} characters`);
      console.log(`\n📄 First 300 characters:\n"${result.text.substring(0, 300)}..."\n`);
    } catch (error: any) {
      console.error('\n❌ ERROR:', error.message);
    }
  }

  console.log(`\n${'='.repeat(60)}`);
  console.log('🎉 Test complete!');
  console.log(`${'='.repeat(60)}\n`);
}

testTranscript()
  .then(() => {
    console.log('✅ Test finished');
    process.exit(0);
  })
  .catch((error) => {
    console.error('❌ Test failed:', error);
    process.exit(1);
  });
