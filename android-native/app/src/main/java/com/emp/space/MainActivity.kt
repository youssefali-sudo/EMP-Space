package com.emp.space

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import org.json.JSONArray
import org.json.JSONObject

private val Navy = Color(0xFF0B1220)
private val Panel = Color(0xFF121D30)
private val Panel2 = Color(0xFF1A2940)
private val Blue = Color(0xFF4385FF)
private val Muted = Color(0xFF91A2BC)
private val White = Color(0xFFF3F6FC)
private val Green = Color(0xFF35C98A)

data class Chat(val id: String, val name: String, val preview: String, val time: String, val avatar: String, val online: Boolean = false, val kind: String = "شخصية")
data class Message(val text: String, val mine: Boolean, val time: String)

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.statusBarColor = android.graphics.Color.rgb(11,18,32)
        window.navigationBarColor = android.graphics.Color.rgb(11,18,32)
        setContent { EmpSpaceApp(getSharedPreferences("emp-space", MODE_PRIVATE)) }
    }
}

@Composable
fun EmpSpaceApp(prefs: android.content.SharedPreferences) {
    val seed = listOf(
        Chat("emp","EMP Space","أهلًا بك في مساحة EMP الجديدة","الآن","E",true,"قناة"),
        Chat("tech","Tech Hub","شفت آخر تحديث؟","09:15","T",true),
        Chat("notes","ملاحظاتي","مساحة خاصة لتدوين أفكارك","أمس","✎"),
        Chat("friends","أصدقاء EMP","صباح الخير يا جماعة","أمس","👥",false,"مجموعة"),
        Chat("news","EMP News","آخر أخبار المنظومة","الثلاثاء","N",false,"قناة")
    )
    var chats by remember { mutableStateOf(seed) }
    var selected by rememberSaveable { mutableStateOf<String?>(null) }
    var tab by rememberSaveable { mutableStateOf("Chats") }
    var search by rememberSaveable { mutableStateOf("") }
    var filter by rememberSaveable { mutableStateOf("الكل") }
    var draft by rememberSaveable { mutableStateOf("") }
    var messages by remember { mutableStateOf(loadMessages(prefs)) }
    var showNewChat by remember { mutableStateOf(false) }
    var newName by remember { mutableStateOf("") }
    var showMenu by remember { mutableStateOf(false) }

    MaterialTheme(colorScheme = darkColorScheme(primary = Blue, background = Navy, surface = Panel, onBackground = White, onSurface = White)) {
        Surface(Modifier.fillMaxSize(), color = Navy) {
            val current = chats.firstOrNull { it.id == selected }
            if (current != null) {
                ChatRoom(
                    chat = current,
                    messages = messages[current.id] ?: emptyList(),
                    draft = draft,
                    onDraft = { draft = it },
                    onBack = { selected = null },
                    onSend = {
                        val value = draft.trim()
                        if (value.isNotEmpty()) {
                            val next = (messages[current.id] ?: emptyList()) + Message(value, true, "الآن")
                            messages = messages + (current.id to next)
                            prefs.edit().putString("messages", encodeMessages(messages)).apply()
                            chats = chats.map { if (it.id == current.id) it.copy(preview = value, time = "الآن") else it }
                            draft = ""
                        }
                    },
                    onMenu = { showMenu = true }
                )
            } else {
                Column(Modifier.fillMaxSize()) {
                    TopBar(tab = tab, onSearch = { search = if (search.isEmpty()) " " else "" }, onAdd = { showNewChat = true }, onMenu = { showMenu = true })
                    when (tab) {
                        "Chats" -> {
                            SearchBox(search, { search = it }, "بحث عن أشخاص أو محادثات")
                            Row(Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 9.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                listOf("الكل","شخصية","مجموعة","قناة").forEach { value ->
                                    FilterChip(selected = filter == value, onClick = { filter = value }, label = { Text(value) }, colors = FilterChipDefaults.filterChipColors(selectedContainerColor = Blue.copy(alpha=.22f), selectedLabelColor = White, labelColor = Muted))
                                }
                            }
                            StoriesRow()
                            LazyColumn(Modifier.weight(1f)) {
                                items(chats.filter { (filter == "الكل" || it.kind == filter) && (it.name.contains(search.trim(), true) || it.preview.contains(search.trim(), true)) }) { chat ->
                                    ChatRow(chat) { selected = chat.id }
                                }
                            }
                        }
                        "Contacts" -> SimpleDirectory("جهات الاتصال", "اكتشف الأشخاص الموجودين على EMP Space", listOf("Tech Hub","EMP News","مجتمع EMP","ملاحظاتي"), { name -> selected = chats.firstOrNull { it.name == name }?.id })
                        "Groups" -> SimpleDirectory("المجموعات", "مجتمعاتك ونقاشاتك", listOf("أصدقاء EMP","مطورو Android","مجتمع EMP التقني"), { showNewChat = true })
                        "Feed" -> FeedScreen()
                        "Settings" -> SettingsScreen()
                        else -> SimpleDirectory("المكالمات", "سجل المكالمات سيظهر هنا بعد تفعيل خدمة الاتصال", listOf("لا توجد مكالمات بعد"), {})
                    }
                    BottomBar(tab) { tab = it }
                }
            }
        }
    }
    if (showNewChat) {
        AlertDialog(
            onDismissRequest = { showNewChat = false },
            title = { Text("محادثة جديدة", color = White) },
            text = { Column { Text("اسم الشخص أو المجموعة", color = Muted); Spacer(Modifier.height(8.dp)); OutlinedTextField(newName, { newName = it }, singleLine = true) } },
            confirmButton = { TextButton(onClick = {
                val name = newName.trim()
                if (name.isNotEmpty()) {
                    val id = "local-${System.currentTimeMillis()}"
                    chats = listOf(Chat(id, name, "ابدأ المحادثة الآن", "الآن", name.take(1), true)) + chats
                    selected = id
                    newName = ""
                    showNewChat = false
                }
            }) { Text("إنشاء") } },
            dismissButton = { TextButton(onClick = { showNewChat = false }) { Text("إلغاء") } },
            containerColor = Panel
        )
    }
    if (showMenu) {
        AlertDialog(onDismissRequest = { showMenu = false }, title = { Text("EMP Space", color = White) }, text = { Text("نسخة Android الأصلية قيد التطوير. الحسابات والمزامنة والمكالمات ستحتاج ربط الخادم.") }, confirmButton = { TextButton(onClick = { showMenu = false }) { Text("حسنًا") } }, containerColor = Panel)
    }
}

@Composable
private fun TopBar(tab: String, onSearch: () -> Unit, onAdd: () -> Unit, onMenu: () -> Unit) {
    Row(Modifier.fillMaxWidth().background(Panel).padding(horizontal = 16.dp, vertical = 14.dp), verticalAlignment = Alignment.CenterVertically) {
        Box(Modifier.size(40.dp).clip(RoundedCornerShape(13.dp)).background(Blue), contentAlignment = Alignment.Center) { Text("E", fontSize = 22.sp, fontWeight = FontWeight.Black, color = White) }
        Spacer(Modifier.width(11.dp))
        Column(Modifier.weight(1f)) {
            Text("EMP Space", color = White, fontWeight = FontWeight.Bold, fontSize = 18.sp)
            Text(if (tab == "Chats") "مراسلة ومجتمعات" else tabTitle(tab), color = Muted, fontSize = 11.sp)
        }
        IconButton(onClick = onSearch) { Icon(Icons.Default.Search, null, tint = Muted) }
        IconButton(onClick = onAdd) { Icon(Icons.Default.Edit, null, tint = White) }
        IconButton(onClick = onMenu) { Icon(Icons.Default.MoreVert, null, tint = Muted) }
    }
}

@Composable
private fun SearchBox(value: String, onChange: (String) -> Unit, hint: String) {
    Row(Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 12.dp).clip(RoundedCornerShape(14.dp)).background(Panel2).padding(horizontal = 13.dp, vertical = 11.dp), verticalAlignment = Alignment.CenterVertically) {
        Icon(Icons.Default.Search, null, tint = Muted, modifier = Modifier.size(18.dp))
        Spacer(Modifier.width(9.dp))
        BasicTextField(value, onChange, modifier = Modifier.weight(1f), singleLine = true, textStyle = androidx.compose.ui.text.TextStyle(color = White, fontSize = 14.sp), decorationBox = { inner -> if (value.isEmpty()) Text(hint, color = Muted, fontSize = 13.sp); inner() })
    }
}

@Composable
private fun StoriesRow() {
    Column {
        Row(Modifier.fillMaxWidth().padding(start = 16.dp, end = 16.dp, top = 5.dp, bottom = 10.dp), verticalAlignment = Alignment.CenterVertically) {
            Text("القصص", color = White, fontWeight = FontWeight.SemiBold)
            Spacer(Modifier.weight(1f))
            Text("عرض الكل", color = Blue, fontSize = 12.sp)
        }
        Row(Modifier.fillMaxWidth().padding(bottom = 14.dp), horizontalArrangement = Arrangement.SpaceEvenly) {
            listOf("أنت" to "+", "EMP" to "E", "Tech" to "T", "News" to "N", "Friends" to "F").forEach { (name, avatar) ->
                Column(horizontalAlignment = Alignment.CenterHorizontally) {
                    Box(Modifier.size(55.dp).clip(CircleShape).background(Panel2).padding(3.dp).clip(CircleShape).background(Blue.copy(alpha=.3f)), contentAlignment = Alignment.Center) { Text(avatar, color = White, fontWeight = FontWeight.Bold, fontSize = 18.sp) }
                    Spacer(Modifier.height(5.dp)); Text(name, color = Muted, fontSize = 10.sp)
                }
            }
        }
        HorizontalDivider(color = Panel2)
    }
}

@Composable
private fun ChatRow(chat: Chat, onClick: () -> Unit) {
    Row(Modifier.fillMaxWidth().clickable(onClick = onClick).padding(horizontal = 16.dp, vertical = 12.dp), verticalAlignment = Alignment.CenterVertically) {
        Box(Modifier.size(54.dp).clip(CircleShape).background(Panel2), contentAlignment = Alignment.Center) {
            Text(chat.avatar, color = Blue, fontWeight = FontWeight.Bold, fontSize = 20.sp)
            if (chat.online) Box(Modifier.align(Alignment.BottomEnd).size(12.dp).clip(CircleShape).background(Green))
        }
        Spacer(Modifier.width(12.dp))
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.Center) {
            Row(verticalAlignment = Alignment.CenterVertically) { Text(chat.name, color = White, fontWeight = FontWeight.SemiBold, fontSize = 15.sp); Spacer(Modifier.width(6.dp)); if (chat.kind == "قناة") Icon(Icons.Default.Campaign, null, tint = Blue, modifier = Modifier.size(14.dp)) }
            Spacer(Modifier.height(4.dp)); Text(chat.preview, color = Muted, fontSize = 12.sp, maxLines = 1)
        }
        Column(horizontalAlignment = Alignment.End) { Text(chat.time, color = Muted, fontSize = 10.sp); Spacer(Modifier.height(8.dp)); if (chat.id == "emp") Box(Modifier.size(8.dp).clip(CircleShape).background(Blue)) }
    }
    HorizontalDivider(color = Panel2.copy(alpha=.6f), modifier = Modifier.padding(start = 82.dp))
}

@Composable
private fun ChatRoom(chat: Chat, messages: List<Message>, draft: String, onDraft: (String) -> Unit, onBack: () -> Unit, onSend: () -> Unit, onMenu: () -> Unit) {
    Column(Modifier.fillMaxSize().background(Navy)) {
        Row(Modifier.fillMaxWidth().background(Panel).padding(horizontal = 7.dp, vertical = 8.dp), verticalAlignment = Alignment.CenterVertically) {
            IconButton(onClick = onBack) { Icon(Icons.Default.ArrowBack, null, tint = White) }
            Box(Modifier.size(42.dp).clip(CircleShape).background(Panel2), contentAlignment = Alignment.Center) { Text(chat.avatar, color = Blue, fontWeight = FontWeight.Bold) }
            Spacer(Modifier.width(10.dp))
            Column(Modifier.weight(1f)) { Text(chat.name, color = White, fontWeight = FontWeight.SemiBold); Text(if (chat.online) "متصل الآن" else chat.kind, color = if (chat.online) Green else Muted, fontSize = 11.sp) }
            IconButton(onClick = onMenu) { Icon(Icons.Default.Call, null, tint = Muted) }
            IconButton(onClick = onMenu) { Icon(Icons.Default.MoreVert, null, tint = Muted) }
        }
        LazyColumn(Modifier.weight(1f).fillMaxWidth().padding(horizontal = 12.dp), reverseLayout = false, contentPadding = PaddingValues(vertical = 16.dp), verticalArrangement = Arrangement.spacedBy(9.dp)) {
            items(messages) { msg ->
                Row(Modifier.fillMaxWidth(), horizontalArrangement = if (msg.mine) Arrangement.End else Arrangement.Start) {
                    Column(Modifier.widthIn(max = 300.dp).clip(RoundedCornerShape(17.dp,17.dp,if (msg.mine) 5.dp else 17.dp,17.dp)).background(if (msg.mine) Color(0xFF174B78) else Panel).padding(horizontal = 13.dp, vertical = 9.dp)) {
                        Text(msg.text, color = White, fontSize = 14.sp)
                        Spacer(Modifier.height(4.dp)); Text(msg.time + if (msg.mine) "  ✓✓" else "", color = Muted, fontSize = 9.sp, modifier = Modifier.align(Alignment.End))
                    }
                }
            }
        }
        Row(Modifier.fillMaxWidth().background(Panel).navigationBarsPadding().imePadding().padding(horizontal = 9.dp, vertical = 8.dp), verticalAlignment = Alignment.CenterVertically) {
            IconButton(onClick = onMenu) { Icon(Icons.Default.AttachFile, null, tint = Muted) }
            BasicTextField(draft, onDraft, modifier = Modifier.weight(1f).clip(RoundedCornerShape(22.dp)).background(Panel2).padding(horizontal = 15.dp, vertical = 12.dp), textStyle = androidx.compose.ui.text.TextStyle(color = White, fontSize = 14.sp), keyboardOptions = KeyboardOptions(imeAction = ImeAction.Send), keyboardActions = KeyboardActions(onSend = { onSend() }), decorationBox = { inner -> if (draft.isEmpty()) Text("اكتب رسالة...", color = Muted, fontSize = 13.sp); inner() })
            Spacer(Modifier.width(6.dp))
            IconButton(onClick = onSend, modifier = Modifier.clip(CircleShape).background(Blue).size(43.dp)) { Icon(Icons.Default.Send, null, tint = White) }
        }
    }
}

@Composable
private fun BottomBar(tab: String, onTab: (String) -> Unit) {
    val items = listOf(Triple("Chats","المحادثات",Icons.Default.Chat), Triple("Contacts","جهات الاتصال",Icons.Default.PeopleAlt), Triple("Groups","المجموعات",Icons.Default.Groups), Triple("Feed","المنشورات",Icons.Default.DynamicFeed), Triple("Settings","الإعدادات",Icons.Default.Settings))
    Row(Modifier.fillMaxWidth().background(Panel).navigationBarsPadding().padding(top = 8.dp, bottom = 5.dp), horizontalArrangement = Arrangement.SpaceAround) {
        items.forEach { (id,label,icon) ->
            Column(Modifier.weight(1f).clickable { onTab(id) }.padding(vertical = 5.dp), horizontalAlignment = Alignment.CenterHorizontally) {
                Icon(icon, null, tint = if (tab == id) Blue else Muted, modifier = Modifier.size(21.dp))
                Spacer(Modifier.height(4.dp)); Text(label, color = if (tab == id) White else Muted, fontSize = 9.sp)
            }
        }
    }
}

@Composable
private fun SimpleDirectory(title: String, subtitle: String, entries: List<String>, onEntry: (String) -> Unit) {
    Column(Modifier.fillMaxSize().padding(16.dp)) {
        Text(title, color = White, fontWeight = FontWeight.Bold, fontSize = 23.sp)
        Spacer(Modifier.height(5.dp)); Text(subtitle, color = Muted, fontSize = 13.sp)
        Spacer(Modifier.height(18.dp))
        entries.forEach { name ->
            Row(Modifier.fillMaxWidth().clip(RoundedCornerShape(14.dp)).background(Panel).clickable { onEntry(name) }.padding(15.dp), verticalAlignment = Alignment.CenterVertically) {
                Box(Modifier.size(42.dp).clip(CircleShape).background(Panel2), contentAlignment = Alignment.Center) { Text(name.take(1), color = Blue, fontWeight = FontWeight.Bold) }
                Spacer(Modifier.width(12.dp)); Text(name, color = White, fontWeight = FontWeight.Medium)
            }
            Spacer(Modifier.height(8.dp))
        }
    }
}

@Composable
private fun FeedScreen() {
    var post by rememberSaveable { mutableStateOf("") }
    var published by remember { mutableStateOf(listOf("أهلًا بك في موجز EMP Space. شارك أفكارك مع المجتمع. ✨", "التقنية تبدأ بفكرة صغيرة تتحول إلى شيء كبير. 🚀")) }
    Column(Modifier.fillMaxSize()) {
        Text("موجز EMP", color = White, fontWeight = FontWeight.Bold, fontSize = 23.sp, modifier = Modifier.padding(16.dp))
        Row(Modifier.fillMaxWidth().padding(horizontal = 16.dp).clip(RoundedCornerShape(14.dp)).background(Panel).padding(10.dp), verticalAlignment = Alignment.CenterVertically) {
            BasicTextField(post, { post = it }, modifier = Modifier.weight(1f), textStyle = androidx.compose.ui.text.TextStyle(color = White), decorationBox = { inner -> if (post.isEmpty()) Text("اكتب منشورًا...", color = Muted); inner() })
            TextButton(onClick = { if (post.isNotBlank()) { published = listOf(post) + published; post = "" } }) { Text("نشر") }
        }
        LazyColumn(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            items(published) { text ->
                Column(Modifier.fillMaxWidth().clip(RoundedCornerShape(16.dp)).background(Panel).padding(15.dp)) {
                    Text("EMP Community", color = Blue, fontWeight = FontWeight.Bold, fontSize = 12.sp)
                    Spacer(Modifier.height(8.dp)); Text(text, color = White, fontSize = 15.sp)
                    Row(Modifier.padding(top = 14.dp), horizontalArrangement = Arrangement.spacedBy(22.dp)) { Text("♡ إعجاب", color = Muted, fontSize = 12.sp); Text("↗ مشاركة", color = Muted, fontSize = 12.sp) }
                }
            }
        }
    }
}

@Composable
private fun SettingsScreen() {
    Column(Modifier.fillMaxSize().padding(16.dp)) {
        Text("الإعدادات", color = White, fontWeight = FontWeight.Bold, fontSize = 23.sp)
        listOf("الملف الشخصي","الخصوصية والأمان","الأجهزة والجلسات","الإشعارات","البيانات والتخزين","المظهر").forEach { title ->
            Row(Modifier.fillMaxWidth().padding(vertical = 12.dp), verticalAlignment = Alignment.CenterVertically) { Icon(Icons.Default.Settings, null, tint = Blue); Spacer(Modifier.width(12.dp)); Text(title, color = White, fontSize = 15.sp) }
            HorizontalDivider(color = Panel2)
        }
    }
}

private fun tabTitle(tab: String) = when(tab) { "Contacts" -> "الأشخاص"; "Groups" -> "المجتمعات"; "Feed" -> "منشورات عامة"; "Settings" -> "حسابك وتفضيلاتك"; else -> "المكالمات" }

private fun loadMessages(prefs: android.content.SharedPreferences): Map<String, List<Message>> {
    return try {
        val root = JSONObject(prefs.getString("messages", "{}") ?: "{}")
        root.keys().asSequence().associateWith { key ->
            val arr = root.getJSONArray(key)
            (0 until arr.length()).map { i -> arr.getJSONObject(i).let { Message(it.getString("text"), it.getBoolean("mine"), it.getString("time")) } }
        }
    } catch (_: Exception) { emptyMap() }
}

private fun encodeMessages(data: Map<String, List<Message>>): String {
    val root = JSONObject()
    data.forEach { (key, values) ->
        val arr = JSONArray()
        values.forEach { msg -> arr.put(JSONObject().put("text", msg.text).put("mine", msg.mine).put("time", msg.time)) }
        root.put(key, arr)
    }
    return root.toString()
}
