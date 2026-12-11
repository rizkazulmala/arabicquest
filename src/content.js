/**
 * Data utama Arabia Quest.
 * Konten yang tersedia saat ini merupakan prototype kelas 7 untuk Qira'ah dan Istima'.
 */

export const worlds = [
 {id:'istima',name:"Istima'",en:'Listening Lab',subtitle:'Pelabuhan Suara',desc:'Dengarkan, kenali informasi, dan pahami percakapan.',icon:'Headphones',tone:'cyan',symbol:'♫',missions:3,available:true},
 {id:'qiraah',name:"Qira'ah",en:'Reading Lab',subtitle:'Kota Pustaka',desc:'Jelajahi teks, temukan gagasan, dan tarik kesimpulan.',icon:'BookOpen',tone:'gold',symbol:'Aa',missions:3,available:true},
 {id:'kitabah',name:'Kitabah',en:'Writing Studio',subtitle:'Studio Pena',desc:'Bangun kalimat dan susun gagasan menjadi tulisan.',icon:'PenLine',tone:'violet',symbol:'✎',missions:6},
 {id:'kalam',name:'Kalam',en:'Speaking Arena',subtitle:'Pasar Cakap',desc:'Latih dialog, respons, dan komunikasi kontekstual.',icon:'MessagesSquare',tone:'pink',symbol:'…',missions:6},
 {id:'nahwu',name:'Nahwu',en:'Grammar Lab',subtitle:'Jembatan Kalimat',desc:'Pahami fungsi kata dan struktur kalimat.',icon:'Network',tone:'blue',symbol:'ن',missions:6},
 {id:'sharaf',name:'Sharaf',en:'Word Factory',subtitle:'Bengkel Kata',desc:'Telusuri akar kata dan perubahan bentuknya.',icon:'Workflow',tone:'orange',symbol:'ف',missions:6},
 {id:'mufradat',name:'Mufradat',en:'Vocabulary Garden',subtitle:'Kebun Kosakata',desc:'Perkaya kosakata dan gunakan dalam konteks.',icon:'Sprout',tone:'green',symbol:'ك',missions:6}
];

export const gradeThemes = {
 7:['Identitas dan perkenalan','Keluarga dan rumah','Sekolah dan kegiatan belajar','Aktivitas sehari-hari','Lingkungan sekitar','Hobi dan waktu luang'],
 8:['Hobi dan minat','Makanan dan kesehatan','Perjalanan dan transportasi','Kegiatan sosial','Tempat umum','Pengalaman dan rencana'],
 9:['Teknologi dan komunikasi','Budaya dan tradisi','Lingkungan dan keberlanjutan','Pendidikan dan cita-cita','Informasi publik','Pengalaman lintas budaya'],
 10:['Kehidupan remaja','Masyarakat dan budaya','Pendidikan dan masa depan','Media dan informasi','Lingkungan global','Interaksi lintas budaya'],
 11:['Isu sosial kontemporer','Pendidikan dan perubahan','Media dan literasi informasi','Lingkungan dan kebijakan','Budaya dan identitas','Argumentasi dan diskusi'],
 12:['Globalisasi dan masyarakat','Sains dan teknologi','Budaya dalam perspektif global','Isu lingkungan kompleks','Teks argumentatif','Sintesis dan komunikasi mandiri']
};
export const curriculumNotice = 'DRAF, BELUM DIPERIKSA GURU. Tema dan aktivitas disusun sebagai rancangan pembelajaran orisinal, bukan kutipan atau klaim isi CP resmi. Perlu dicocokkan dengan SK Dirjen Pendis No. 9941/2025 dan CP BSKAP 046/H/KR/2025 sebelum diterbitkan.';

// Membaca opsi yang disimpan sebagai pasangan [teks Arab, arti Indonesia],
// atau sebagai tiga label Indonesia untuk pertanyaan kosakata/ungkapan.
export function toMissionOptions(values = []) {
  if (values.length >= 6) {
    return [0, 1, 2].map((index) => ({
      id: String(index),
      arabic: values[index * 2] ?? '',
      label: values[index * 2 + 1] ?? '',
    }));
  }
  return values.slice(0, 3).map((label, index) => ({
    id: String(index),
    label: String(label ?? ''),
    arabic: '',
  }));
}

const qiraahTexts = [
 {title:'Perpustakaan Sekolah',ar:'الْمَكْتَبَةُ الْمَدْرَسِيَّةُ',text:'فِي مَدْرَسَتِي مَكْتَبَةٌ كَبِيرَةٌ. فِيهَا كُتُبٌ كَثِيرَةٌ. أَذْهَبُ إِلَيْهَا بَعْدَ الدَّرْسِ لِأَقْرَأَ وَأَتَعَلَّمَ.',translation:'Di sekolahku ada perpustakaan besar. Di dalamnya terdapat banyak buku. Aku pergi ke sana setelah pelajaran untuk membaca dan belajar.',vocab:[['الْمَكْتَبَةُ','perpustakaan'],['كَبِيرَةٌ','besar'],['كُتُبٌ','buku-buku'],['بَعْدَ','setelah']]},
 {title:'Jadwal Kegiatan',ar:'الْأَنْشِطَةُ الْيَوْمِيَّةُ',text:'يَبْدَأُ الدَّرْسُ فِي السَّاعَةِ السَّابِعَةِ. بَعْدَ الدِّرَاسَةِ يَلْعَبُ الطُّلَّابُ فِي الْمَلْعَبِ، ثُمَّ يَعُودُونَ إِلَى الْبَيْتِ.',translation:'Pelajaran dimulai pukul tujuh. Setelah belajar, para siswa bermain di lapangan, kemudian pulang ke rumah.',vocab:[['يَبْدَأُ','dimulai'],['السَّاعَةُ','jam'],['الطُّلَّابُ','para siswa'],['الْمَلْعَبُ','lapangan']]},
 {title:'Menjaga Lingkungan',ar:'الْمُحَافَظَةُ عَلَى الْبِيئَةِ',text:'يَجِبُ عَلَيْنَا أَنْ نُحَافِظَ عَلَى نَظَافَةِ الْمَدْرَسَةِ. نَضَعُ النُّفَايَاتِ فِي السَّلَّةِ وَنَزْرَعُ الْأَشْجَارَ لِنَجْعَلَ الْبِيئَةَ جَمِيلَةً.',translation:'Kita harus menjaga kebersihan sekolah. Kita meletakkan sampah di tempat sampah dan menanam pohon agar lingkungan menjadi indah.',vocab:[['نُحَافِظُ','kita menjaga'],['النَّظَافَةُ','kebersihan'],['النُّفَايَاتُ','sampah'],['الْأَشْجَارُ','pepohonan']]}
];
const qSets = [
 [
 ['أَيْنَ الْمَكْتَبَةُ؟','Di mana perpustakaan itu?',['فِي الْمَدْرَسَةِ','Di sekolah','فِي السُّوقِ','Di pasar','فِي الْبَيْتِ','Di rumah'],0,'Teks menyebutkan فِي مَدْرَسَتِي, artinya di sekolahku.'],
 ['مَاذَا فِي الْمَكْتَبَةِ؟','Apa yang ada di perpustakaan?',['طُلَّابٌ فَقَطْ','Hanya siswa','كُتُبٌ كَثِيرَةٌ','Banyak buku','مَلَاعِبُ','Lapangan'],1,'Frasa كُتُبٌ كَثِيرَةٌ berarti banyak buku.'],
 ['مَتَى يَذْهَبُ الْكَاتِبُ إِلَى الْمَكْتَبَةِ؟','Kapan tokoh pergi ke perpustakaan?',['قَبْلَ الدَّرْسِ','Sebelum pelajaran','بَعْدَ الدَّرْسِ','Setelah pelajaran','لَيْلًا','Malam hari'],1,'Teks menyebut بَعْدَ الدَّرْسِ, setelah pelajaran.'],
 ['لِمَاذَا يَذْهَبُ إِلَى الْمَكْتَبَةِ؟','Mengapa ia pergi ke perpustakaan?',['لِيَأْكُلَ','Untuk makan','لِيَلْعَبَ','Untuk bermain','لِيَقْرَأَ وَيَتَعَلَّمَ','Untuk membaca dan belajar'],2,'Tujuan disebutkan pada لِأَقْرَأَ وَأَتَعَلَّمَ.'],
 ['مَا مُفْرَدُ كُتُبٌ؟','Apa bentuk tunggal dari كُتُبٌ?',['كِتَابٌ','Buku','كَاتِبٌ','Penulis','مَكْتَبٌ','Meja/kantor'],0,'كُتُبٌ adalah bentuk jamak dari كِتَابٌ.'],
 ['مَا مَعْنَى كَبِيرَةٌ؟','Apa arti كَبِيرَةٌ?',['kecil','besar','dekat'],1,'كَبِيرَةٌ berarti besar; bentuk feminin dari كَبِيرٌ.'],
 ['مَا الْفِكْرَةُ الرَّئِيسَةُ؟','Apa gagasan utama teks?',['وَصْفُ الْمَكْتَبَةِ وَفَائِدَتِهَا','Deskripsi perpustakaan dan manfaatnya','رِحْلَةٌ إِلَى السُّوقِ','Perjalanan ke pasar','لَعِبُ كُرَةِ الْقَدَمِ','Bermain sepak bola'],0,'Teks menggambarkan perpustakaan dan kegiatan membaca serta belajar.'],
 ['أَيُّ عُنْوَانٍ أَنْسَبُ؟','Judul mana yang paling sesuai?',['الرِّيَاضَةُ','Olahraga','الْمَكْتَبَةُ الْمَدْرَسِيَّةُ','Perpustakaan sekolah','الطَّعَامُ','Makanan'],1,'Isi bacaan berpusat pada perpustakaan sekolah.'],
 ['مَا الَّذِي يُمْكِنُ اسْتِنْتَاجُهُ؟','Apa yang dapat disimpulkan?',['الْمَكْتَبَةُ مَكَانٌ لِلتَّعَلُّمِ','Perpustakaan tempat belajar','الْمَكْتَبَةُ مَكَانٌ لِلنَّوْمِ','Tempat tidur','الْمَكْتَبَةُ مَغْلَقَةٌ دَائِمًا','Selalu tutup'],0,'Kegiatan membaca dan belajar menunjukkan fungsi perpustakaan sebagai tempat belajar.'],
 ['مَا ضِدُّ كَبِيرَةٌ؟','Apa lawan kata كَبِيرَةٌ?',['طَوِيلَةٌ','panjang','صَغِيرَةٌ','kecil','جَدِيدَةٌ','baru'],1,'صَغِيرَةٌ berarti kecil, lawan dari كَبِيرَةٌ.']
 ],
 [
 ['مَتَى يَبْدَأُ الدَّرْسُ؟','Kapan pelajaran dimulai?',['فِي السَّاعَةِ السَّابِعَةِ','Pukul tujuh','فِي السَّاعَةِ التَّاسِعَةِ','Pukul sembilan','لَيْلًا','Malam hari'],0,'Kalimat pertama menyebut السَّاعَةِ السَّابِعَةِ.'],
 ['أَيْنَ يَلْعَبُ الطُّلَّابُ؟','Di mana siswa bermain?',['فِي الْمَكْتَبَةِ','Di perpustakaan','فِي الْمَلْعَبِ','Di lapangan','فِي الْفَصْلِ','Di kelas'],1,'الْمَلْعَبِ berarti lapangan/tempat bermain.'],
 ['مَاذَا يَفْعَلُونَ بَعْدَ اللَّعِبِ؟','Apa yang mereka lakukan setelah bermain?',['يَعُودُونَ إِلَى الْبَيْتِ','Pulang ke rumah','يَنَامُونَ','Tidur','يَذْهَبُونَ إِلَى السُّوقِ','Pergi ke pasar'],0,'ثُمَّ يَعُودُونَ إِلَى الْبَيْتِ berarti kemudian pulang ke rumah.'],
 ['مَا مَعْنَى يَبْدَأُ؟','Apa arti يَبْدَأُ?',['berakhir','dimulai','beristirahat'],1,'يَبْدَأُ berarti memulai/dimulai.'],
 ['مَا جَمْعُ طَالِبٌ؟','Apa bentuk jamak طَالِبٌ?',['طُلَّابٌ','siswa-siswa','طَالِبَةٌ','siswi','مَطْلَبٌ','permintaan'],0,'طُلَّابٌ adalah bentuk jamak dari طَالِبٌ.'],
 ['مَا الْفِكْرَةُ الرَّئِيسَةُ؟','Apa gagasan utama bacaan?',['جَدْوَلُ يَوْمِ الطُّلَّابِ','Jadwal kegiatan siswa','وَصْفُ الْمَكْتَبَةِ','Deskripsi perpustakaan','رِحْلَةٌ طَوِيلَةٌ','Perjalanan jauh'],0,'Bacaan menjelaskan urutan kegiatan siswa dalam sehari.'],
 ['مَاذَا تَدُلُّ كَلِمَةُ ثُمَّ؟','Apa fungsi kata ثُمَّ?',['الزَّمَانُ وَالتَّرْتِيبُ','Urutan waktu','الْمَكَانُ','Tempat','النَّفْيُ','Penyangkalan'],0,'ثُمَّ menghubungkan dua peristiwa secara berurutan.'],
 ['هَلْ يَلْعَبُ الطُّلَّابُ قَبْلَ الدِّرَاسَةِ؟','Apakah siswa bermain sebelum belajar?',['نَعَمْ','Ya','لَا','Tidak','لَا نَعْلَمُ','Tidak diketahui'],1,'Teks menyatakan bermain setelah kegiatan belajar.'],
 ['مَا التَّرْتِيبُ الصَّحِيحُ؟','Urutan yang benar?',['دَرْسٌ ← لَعِبٌ ← عَوْدَةٌ','Belajar–bermain–pulang','لَعِبٌ ← دَرْسٌ ← نَوْمٌ','Bermain–belajar–tidur','عَوْدَةٌ ← دَرْسٌ ← لَعِبٌ','Pulang–belajar–bermain'],0,'Urutan ini mengikuti informasi teks.'],
 ['مَا الْعُنْوَانُ الْأَنْسَبُ؟','Judul yang paling sesuai?',['الْأَنْشِطَةُ الْيَوْمِيَّةُ','Kegiatan sehari-hari','الطَّعَامُ الصِّحِّيُّ','Makanan sehat','الْمَدْرَسَةُ الْجَدِيدَةُ','Sekolah baru'],0,'Isi teks adalah urutan kegiatan siswa.']
 ],
 [
 ['مَاذَا يَجِبُ عَلَيْنَا أَنْ نُحَافِظَ؟','Apa yang harus kita jaga?',['نَظَافَةَ الْمَدْرَسَةِ','Kebersihan sekolah','الْأَلْعَابَ','Permainan','الطَّعَامَ','Makanan'],0,'Teks menyebut نَظَافَةِ الْمَدْرَسَةِ.'],
 ['أَيْنَ نَضَعُ النُّفَايَاتِ؟','Di mana kita meletakkan sampah?',['فِي الْفَصْلِ','Di kelas','فِي السَّلَّةِ','Di tempat sampah','فِي الْحَقِيبَةِ','Di tas'],1,'السَّلَّةُ berarti keranjang/tempat sampah.'],
 ['مَاذَا نَزْرَعُ؟','Apa yang kita tanam?',['الْأَشْجَارَ','Pepohonan','الْكُتُبَ','Buku','الْأَقْلَامَ','Pulpen'],0,'الْأَشْجَارَ berarti pepohonan.'],
 ['مَا مَعْنَى الْبِيئَةُ؟','Apa arti الْبِيئَةُ?',['lingkungan','perpustakaan','perjalanan'],0,'الْبِيئَةُ berarti lingkungan.'],
 ['مَا هَدَفُ زِرَاعَةِ الْأَشْجَارِ؟','Apa tujuan menanam pohon?',['جَعْلُ الْبِيئَةِ جَمِيلَةً','Membuat lingkungan indah','زِيَادَةُ النُّفَايَاتِ','Menambah sampah','إِغْلَاقُ الْمَدْرَسَةِ','Menutup sekolah'],0,'Frasa لِنَجْعَلَ الْبِيئَةَ جَمِيلَةً menyatakan tujuan.'],
 ['مَا نَوْعُ النَّصِّ؟','Apa jenis teks ini?',['نَصٌّ إِرْشَادِيٌّ','Teks imbauan/petunjuk','حِوَارٌ تَارِيخِيٌّ','Dialog sejarah','قِصَّةٌ خَيَالِيَّةٌ','Cerita fiksi'],0,'Teks berisi ajakan dan tindakan menjaga lingkungan.'],
 ['مَا الْفِكْرَةُ الرَّئِيسَةُ؟','Apa gagasan utama?',['الْمُحَافَظَةُ عَلَى الْبِيئَةِ','Menjaga lingkungan','أَهَمِّيَّةُ الرِّيَاضَةِ','Pentingnya olahraga','وَصْفُ الْمَكْتَبَةِ','Deskripsi perpustakaan'],0,'Seluruh kalimat mendukung tema menjaga lingkungan.'],
 ['مَا مَعْنَى يَجِبُ؟','Apa arti يَجِبُ?',['boleh','harus','mungkin'],1,'يَجِبُ عَلَيْنَا berarti kita harus.'],
 ['مَاذَا يُمْكِنُ أَنْ نَسْتَنْتِجَ؟','Apa kesimpulan yang tepat?',['النَّظَافَةُ مَسْؤُولِيَّةٌ مُشْتَرَكَةٌ','Kebersihan adalah tanggung jawab bersama','النُّفَايَاتُ مُفِيدَةٌ دَائِمًا','Sampah selalu bermanfaat','زِرَاعَةُ الْأَشْجَارِ غَيْرُ مُهِمَّةٍ','Menanam pohon tidak penting'],0,'Ajakan menggunakan kata عَلَيْنَا menunjukkan tanggung jawab bersama.'],
 ['أَيُّ عَمَلٍ يُوَافِقُ النَّصَّ؟','Tindakan mana yang sesuai teks?',['رَمْيُ الْقُمَامَةِ فِي الطَّرِيقِ','Membuang sampah di jalan','زِرَاعَةُ شَجَرَةٍ','Menanam pohon','تَرْكُ الْمَكَانِ وَسِخًا','Membiarkan tempat kotor'],1,'Menanam pohon disebut langsung dalam teks sebagai tindakan positif.']
 ]
];
export const qiraahMissions = qiraahTexts.map((t,i)=>({id:`qiraah-g7-m${i+1}`,world:'qiraah',grade:7,semester:1,number:i+1,title:t.title,subtitle:['Membaca untuk menemukan informasi','Menyusun urutan dan memahami hubungan','Menilai informasi dan menyimpulkan'][i],status:'draft_unverified',duration:8,story:t,questions:qSets[i].map((q,j)=>({id:`q${j+1}`,arabic:q[0],prompt:q[1],options:toMissionOptions(q[2]),answer:String(q[3]),explanation:q[4],skill:j<4?'Pemahaman informasi':j<6?'Kosakata dan struktur':'Interpretasi dan penalaran'}))}));
const istimaTranscripts=[
 {title:'Di Ruang Kelas',arabic:'فِي الْفَصْلِ',transcript:'السَّلَامُ عَلَيْكُمْ. صَبَاحُ الْخَيْرِ. الْيَوْمَ نَدْرُسُ اللُّغَةَ الْعَرَبِيَّةَ فِي الْفَصْلِ.',translation:'Assalamu’alaikum. Selamat pagi. Hari ini kita belajar Bahasa Arab di kelas.',questions:[['أَيْنَ يَدْرُسُ الطُّلَّابُ؟','Di mana siswa belajar?',['فِي الْفَصْلِ','Di kelas','فِي الْمَكْتَبَةِ','Di perpustakaan','فِي الْمَلْعَبِ','Di lapangan'],0,'Audio menyebut فِي الْفَصْلِ, di dalam kelas.'],['مَاذَا يَدْرُسُونَ؟','Apa yang mereka pelajari?',['اللُّغَةَ الْعَرَبِيَّةَ','Bahasa Arab','الرِّيَاضِيَّاتِ','Matematika','التَّارِيخَ','Sejarah'],0,'Audio menyebut اللُّغَةَ الْعَرَبِيَّةَ.']]},
 {title:'Membuat Janji',arabic:'مَوْعِدٌ بَعْدَ الدَّرْسِ',transcript:'هَلْ تَذْهَبُ إِلَى الْمَكْتَبَةِ بَعْدَ الدَّرْسِ؟ نَعَمْ، أَلْتَقِي بِكَ هُنَاكَ فِي السَّاعَةِ الثَّالِثَةِ.',translation:'Apakah kamu pergi ke perpustakaan setelah pelajaran? Ya, aku bertemu denganmu di sana pukul tiga.',questions:[['أَيْنَ يَلْتَقِي الصَّدِيقَانِ؟','Di mana kedua teman bertemu?',['فِي الْمَكْتَبَةِ','Di perpustakaan','فِي الْمَطْعَمِ','Di restoran','فِي الْبَيْتِ','Di rumah'],0,'Percakapan menyebut أَلْتَقِي بِكَ هُنَاكَ setelah pertanyaan tentang perpustakaan.'],['مَتَى الْمَوْعِدُ؟','Kapan janji bertemu?',['فِي السَّاعَةِ الثَّالِثَةِ','Pukul tiga','فِي السَّاعَةِ الْخَامِسَةِ','Pukul lima','فِي الصَّبَاحِ','Pagi hari'],0,'Audio menyebut فِي السَّاعَةِ الثَّالِثَةِ.']]},
 {title:'Rencana Akhir Pekan',arabic:'خُطَّةُ عُطْلَةِ نِهَايَةِ الْأُسْبُوعِ',transcript:'فِي يَوْمِ السَّبْتِ أَزُورُ جَدَّتِي. وَفِي يَوْمِ الْأَحَدِ أَقْرَأُ كِتَابًا وَأُسَاعِدُ أُسْرَتِي فِي الْبَيْتِ.',translation:'Pada hari Sabtu aku mengunjungi nenekku. Pada hari Minggu aku membaca buku dan membantu keluargaku di rumah.',questions:[['مَنْ يَزُورُ الْمُتَحَدِّثُ؟','Siapa yang dikunjungi pembicara?',['جَدَّتَهُ','Neneknya','مُعَلِّمَهُ','Gurunya','صَدِيقَهُ','Temannya'],0,'Audio menyebut أَزُورُ جَدَّتِي.'],['مَاذَا يَفْعَلُ يَوْمَ الْأَحَدِ؟','Apa yang dilakukan hari Minggu?',['يَقْرَأُ وَيُسَاعِدُ أُسْرَتَهُ','Membaca dan membantu keluarga','يَذْهَبُ إِلَى الْمَدْرَسَةِ','Pergi ke sekolah','يَلْعَبُ كُرَةَ الْقَدَمِ','Bermain sepak bola'],0,'Audio menyebut أَقْرَأُ كِتَابًا وَأُسَاعِدُ أُسْرَتِي.']]}
];
export const istimaMissions=istimaTranscripts.map((t,i)=>({id:`istima-g7-m${i+1}`,world:'istima',grade:7,semester:1,number:i+1,title:t.title,subtitle:'Dengarkan audio dan temukan informasi penting',status:'draft_unverified',duration:6,story:t,questions:t.questions.map((q,j)=>({id:`i${j+1}`,arabic:q[0],prompt:q[1],options:toMissionOptions(q[2]),answer:String(q[3]),explanation:q[4],skill:'Pemahaman simakan'}))}));
// allPrototypeMissions is exported after the complete listening set below.
// Extend each listening lesson to a 10-item assessment with varied listening skills.
const listeningExtensions = [
 [
  ['مَا التَّحِيَّةُ الَّتِي سُمِعَتْ أَوَّلًا؟','Sapaan apa yang terdengar pertama?',['السَّلَامُ عَلَيْكُمْ','Assalamu’alaikum','إِلَى اللِّقَاءِ','Sampai jumpa','شُكْرًا','Terima kasih'],0,'Ungkapan pembuka audio adalah السَّلَامُ عَلَيْكُمْ.'],
  ['مَا مَعْنَى صَبَاحُ الْخَيْرِ؟','Apa arti صَبَاحُ الْخَيْرِ?',['Selamat pagi','Selamat malam','Selamat tinggal'],0,'صَبَاحُ الْخَيْرِ merupakan ungkapan selamat pagi.'],
  ['مَا الْمَوْضُوعُ الرَّئِيسُ؟','Apa topik utama audio?',['الدِّرَاسَةُ فِي الْفَصْلِ','Belajar di kelas','السَّفَرُ','Perjalanan','التَّسَوُّقُ','Berbelanja'],0,'Audio membicarakan kegiatan belajar Bahasa Arab di kelas.'],
  ['مَا الَّذِي يُمْكِنُ اسْتِنْتَاجُهُ؟','Apa yang dapat disimpulkan?',['الْمُتَحَدِّثُ يُحَيِّي الْحَاضِرِينَ','Pembicara menyapa orang yang hadir','الْمُتَحَدِّثُ يَطْلُبُ الطَّعَامَ','Pembicara memesan makanan','الْمُتَحَدِّثُ يُوَدِّعُ الْأَصْدِقَاءَ','Pembicara berpamitan'],0,'Sapaan di awal dan ungkapan selamat pagi menunjukkan pembicara sedang menyapa.'],
  ['أَيُّ كَلِمَةٍ تَدُلُّ عَلَى مَكَانِ التَّعَلُّمِ؟','Kata mana menunjukkan tempat belajar?',['الْفَصْلِ','Kelas','صَبَاحُ','Pagi','الْيَوْمَ','Hari ini'],0,'الْفَصْلِ berarti kelas.'],
  ['كَمْ مَعْلُومَةً أَسَاسِيَّةً ذُكِرَتْ؟','Informasi utama apa yang disampaikan?',['Sapaan, waktu, dan pelajaran','Harga dan jumlah barang','Arah dan transportasi'],0,'Audio memuat sapaan, waktu pagi, dan pelajaran Bahasa Arab.'],
  ['مَا الْعِبَارَةُ الَّتِي تَدُلُّ عَلَى الْيَوْمِ؟','Ungkapan mana berarti hari ini?',['الْيَوْمَ','Hari ini','غَدًا','Besok','أَمْسِ','Kemarin'],0,'الْيَوْمَ berarti hari ini.'],
  ['مَا الْمَقْصُودُ بِاللُّغَةِ الْعَرَبِيَّةِ؟','Apa yang dimaksud اللُّغَةُ الْعَرَبِيَّةُ?',['Bahasa Arab','Bahasa Inggris','Bahasa Indonesia'],0,'اللُّغَةُ الْعَرَبِيَّةُ berarti Bahasa Arab.']
 ],
 [
  ['مَا السُّؤَالُ الَّذِي طُرِحَ؟','Apa pertanyaan yang diajukan?',['Apakah kamu pergi ke perpustakaan setelah pelajaran?','Apakah kamu sudah makan?','Apakah kamu pergi besok?'],0,'Audio dimulai dengan pertanyaan tentang pergi ke perpustakaan setelah pelajaran.'],
  ['مَا مَعْنَى أَلْتَقِي بِكَ؟','Apa arti أَلْتَقِي بِكَ?',['Aku bertemu denganmu','Aku menulis untukmu','Aku menunggu bus'],0,'أَلْتَقِي بِكَ berarti aku bertemu denganmu.'],
  ['مَا الْمَوْضُوعُ الرَّئِيسُ؟','Apa topik utama percakapan?',['Membuat janji bertemu','Memesan makanan','Membeli buku'],0,'Percakapan membahas rencana bertemu di perpustakaan.'],
  ['مَا الْمَعْلُومَةُ الَّتِي تَحْتَاجُ إِلَى تَذَكُّرِهَا؟','Informasi apa yang perlu diingat?',['Tempat dan waktu pertemuan','Warna pakaian','Harga buku'],0,'Tempat dan waktu disebutkan secara jelas.'],
  ['مَاذَا تَدُلُّ كَلِمَةُ هُنَاكَ؟','Apa arti هُنَاكَ?',['Di sana','Di sini','Sekarang'],0,'هُنَاكَ berarti di sana.'],
  ['هَلْ وَافَقَ الشَّخْصُ عَلَى الْمَوْعِدِ؟','Apakah orang tersebut menyetujui janji?',['نَعَمْ','Ya','لَا','Tidak','لَا نَعْلَمُ','Tidak diketahui'],0,'Jawaban نَعَمْ menunjukkan persetujuan.'],
  ['مَا الَّذِي يُمْكِنُ اسْتِنْتَاجُهُ؟','Apa yang dapat disimpulkan?',['الشَّخْصَانِ يُخَطِّطَانِ لِلِقَاءِ','Kedua orang merencanakan pertemuan','الشَّخْصَانِ فِي رِحْلَةٍ','Keduanya sedang bepergian','الشَّخْصَانِ يَتَشَاجَرَانِ','Keduanya bertengkar'],0,'Pertanyaan dan jawaban menunjukkan kesepakatan untuk bertemu.'],
  ['مَا مَعْنَى بَعْدَ الدَّرْسِ؟','Apa arti بَعْدَ الدَّرْسِ?',['Setelah pelajaran','Sebelum pelajaran','Saat malam'],0,'بَعْدَ الدَّرْسِ berarti setelah pelajaran.']
 ],
 [
  ['فِي أَيِّ يَوْمٍ يَزُورُ جَدَّتَهُ؟','Pada hari apa ia mengunjungi neneknya?',['يَوْمَ السَّبْتِ','Hari Sabtu','يَوْمَ الْأَحَدِ','Hari Minggu','يَوْمَ الْجُمُعَةِ','Hari Jumat'],0,'Audio menyebut فِي يَوْمِ السَّبْتِ.'],
  ['مَاذَا يَفْعَلُ يَوْمَ السَّبْتِ؟','Apa yang dilakukan pada hari Sabtu?',['يَزُورُ جَدَّتَهُ','Mengunjungi nenek','يَقْرَأُ كِتَابًا','Membaca buku','يَذْهَبُ إِلَى الْمَدْرَسَةِ','Pergi ke sekolah'],0,'Audio menyebut أَزُورُ جَدَّتِي.'],
  ['مَا الْمَوْضُوعُ الرَّئِيسُ؟','Apa topik utama audio?',['خُطَّةُ عُطْلَةِ نِهَايَةِ الْأُسْبُوعِ','Rencana akhir pekan','جَدْوَلُ الدِّرَاسَةِ','Jadwal belajar','رِحْلَةٌ إِلَى الْبَحْرِ','Perjalanan ke laut'],0,'Audio menyampaikan rencana kegiatan hari Sabtu dan Minggu.'],
  ['مَا الْعَمَلَانِ فِي يَوْمِ الْأَحَدِ؟','Dua kegiatan apa pada hari Minggu?',['Membaca dan membantu keluarga','Mengunjungi nenek dan berenang','Belajar dan berbelanja'],0,'Audio menyebut أَقْرَأُ كِتَابًا وَأُسَاعِدُ أُسْرَتِي.'],
  ['مَا مَعْنَى أُسَاعِدُ؟','Apa arti أُسَاعِدُ?',['Aku membantu','Aku mengunjungi','Aku bepergian'],0,'أُسَاعِدُ berarti aku membantu.'],
  ['أَيْنَ يُسَاعِدُ أُسْرَتَهُ؟','Di mana ia membantu keluarganya?',['فِي الْبَيْتِ','Di rumah','فِي الْمَكْتَبَةِ','Di perpustakaan','فِي الْمَدْرَسَةِ','Di sekolah'],0,'Audio menyebut فِي الْبَيْتِ.'],
  ['مَا التَّرْتِيبُ الصَّحِيحُ؟','Urutan yang benar?',['زيارة الجدة يوم السبت ثم القراءة والمساعدة يوم الأحد','Mengunjungi nenek Sabtu, membaca dan membantu Minggu','Membantu keluarga Sabtu lalu mengunjungi nenek Minggu','Membaca Minggu lalu sekolah Sabtu'],0,'Urutan hari dan aktivitas sesuai audio.'],
  ['مَا الَّذِي يُمْكِنُ اسْتِنْتَاجُهُ؟','Apa yang dapat disimpulkan?',['يُخَطِّطُ لِقَضَاءِ وَقْتٍ مَعَ الْأُسْرَةِ','Ia merencanakan waktu bersama keluarga','لَا يُحِبُّ الْقِرَاءَةَ','Ia tidak suka membaca','يَعْمَلُ فِي الْمَكْتَبَةِ','Ia bekerja di perpustakaan'],0,'Kunjungan keluarga dan membantu di rumah menunjukkan kegiatan bersama keluarga.']
 ]
];
function extendListening(mission,index){const extras=listeningExtensions[index].map((q,j)=>({id:`i${j+3}`,arabic:q[0],prompt:q[1],options:toMissionOptions(q[2]),answer:String(q[3]),explanation:q[4],skill:j%2?'Kosakata kontekstual':'Inferensi simakan'}));return {...mission,questions:[...mission.questions,...extras]};}
export const completeIstimaMissions=istimaMissions.map((m,i)=>extendListening(m,i));

export const allPrototypeMissions=[...qiraahMissions,...completeIstimaMissions];
