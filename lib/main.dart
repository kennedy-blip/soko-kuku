import 'dart:convert';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'models/farm_models.dart';
import 'storage/farm_store.dart';
import 'theme/app_theme.dart';

Future<void> main() async { WidgetsFlutterBinding.ensureInitialized(); final store=FarmStore(); await store.load(); runApp(SokoKukuApp(store:store)); }

class SokoKukuApp extends StatefulWidget { const SokoKukuApp({super.key,required this.store}); final FarmStore store; @override State<SokoKukuApp> createState()=>_SokoKukuAppState(); }
class _SokoKukuAppState extends State<SokoKukuApp>{
  FarmTheme theme=FarmTheme.obsidian; bool admin=true;
  @override Widget build(BuildContext context)=>MaterialApp(debugShowCheckedModeBanner:false,title:'SokoKuku',theme:AppTheme.data(theme),home:FarmShell(store:widget.store,theme:theme,admin:admin,onTheme:(v)=>setState(()=>theme=v),onRole:(v)=>setState(()=>admin=v)));
}

class FarmShell extends StatefulWidget { const FarmShell({super.key,required this.store,required this.theme,required this.admin,required this.onTheme,required this.onRole}); final FarmStore store; final FarmTheme theme; final bool admin; final ValueChanged<FarmTheme> onTheme; final ValueChanged<bool> onRole; @override State<FarmShell> createState()=>_FarmShellState(); }
class _FarmShellState extends State<FarmShell>{
 int tab=0; void refresh()=>setState((){});
 final labels=['Flocks','Egg Trays','Vaccines','Settings']; final icons=[Icons.pets_outlined,Icons.egg_alt_outlined,Icons.medical_services_outlined,Icons.tune];
 @override Widget build(BuildContext context){
  final wide=MediaQuery.sizeOf(context).width>=850;
  final pages=[FlocksScreen(store:widget.store,admin:widget.admin,onChanged:refresh),EggsScreen(store:widget.store,onChanged:refresh),VaccinesScreen(store:widget.store,onChanged:refresh),SettingsScreen(store:widget.store,theme:widget.theme,admin:widget.admin,onTheme:widget.onTheme,onRole:widget.onRole)];
  return Scaffold(body:SafeArea(child:Row(children:[if(wide)NavigationRail(extended:true,selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),leading:const Padding(padding:EdgeInsets.all(20),child:Brand()),destinations:[for(int i=0;i<4;i++)NavigationRailDestination(icon:Icon(icons[i]),label:Text(labels[i]))]),Expanded(child:Column(children:[Padding(padding:const EdgeInsets.fromLTRB(20,14,20,8),child:Row(children:[const Expanded(child:Brand()),Chip(avatar:const Icon(Icons.cloud_off,size:15),label:const Text('Offline ready')),const SizedBox(width:8),Chip(label:Text(widget.admin?'OWNER':'ATTENDANT'))])),Expanded(child:AnimatedSwitcher(duration:const Duration(milliseconds:260),child:KeyedSubtree(key:ValueKey(tab),child:pages[tab])))]))])),bottomNavigationBar:wide?null:NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:[for(int i=0;i<4;i++)NavigationDestination(icon:Icon(icons[i]),label:labels[i])])); }
}

class Brand extends StatelessWidget{const Brand({super.key});@override Widget build(BuildContext context)=>Row(children:[Container(width:40,height:40,decoration:BoxDecoration(color:Theme.of(context).colorScheme.primary.withValues(alpha:.18),borderRadius:BorderRadius.circular(13)),child:const Icon(Icons.egg_alt,color:Color(0xffd8a64c))),const SizedBox(width:10),Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('SokoKuku',style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900)),Text('POULTRY OPERATIONS OS',style:Theme.of(context).textTheme.labelSmall?.copyWith(letterSpacing:1.3))])]);}
class PageFrame extends StatelessWidget {
  const PageFrame({super.key, required this.title, required this.subtitle, required this.child, this.action});
  final String title, subtitle;
  final Widget child;
  final Widget? action;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
                          Text(subtitle, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).hintColor)),
                        ],
                      ),
                    ),
                    if (action != null) action!,
                  ],
                ),
                const SizedBox(height: 22),
                child,
              ],
            ),
          ),
        ),
      );
}
class Metric extends StatelessWidget{const Metric(this.label,this.value,this.icon,{super.key,this.note = ''});final String label,value;final String note;final IconData icon;@override Widget build(BuildContext context)=>Card(child:Padding(padding:const EdgeInsets.all(17),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:Theme.of(context).colorScheme.primary),const SizedBox(height:12),Text(value,style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.w900)),Text(label,style:const TextStyle(fontWeight:FontWeight.w700)),if(note.isNotEmpty)Text(note,style:Theme.of(context).textTheme.bodySmall)])));}
class FlocksScreen extends StatelessWidget{const FlocksScreen({super.key,required this.store,required this.admin,required this.onChanged});final FarmStore store;final bool admin;final VoidCallback onChanged;
 @override Widget build(BuildContext context){final active=store.flocks.where((e)=>!e.closed).toList();return PageFrame(title:'Flock command',subtitle:'Live bird count, feed efficiency and batch performance',action:FilledButton.icon(onPressed:()=>_add(context),icon:const Icon(Icons.add),label:const Text('New flock')),child:Column(children:[GridView.count(crossAxisCount:MediaQuery.sizeOf(context).width>700?3:2,shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),childAspectRatio:1.65,children:[Metric('Active birds','${store.totalBirds}',Icons.pets,note:'Across active houses'),Metric('Active batches','${active.length}',Icons.home_work,note:'Registered flocks'),Metric('Feed logged','${active.fold<double>(0,(s,e)=>s+e.feedKg).toStringAsFixed(0)} kg',Icons.grass,note:'All recorded feed')]),const SizedBox(height:14),for(final b in store.flocks)Card(child:ExpansionTile(title:Text(b.name,style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text('${b.house} • ${b.type.name.toUpperCase()} • Day ${b.ageDays}'),trailing:Text('${b.liveBirds} birds',style:const TextStyle(fontWeight:FontWeight.bold)),childrenPadding:const EdgeInsets.all(16),children:[Wrap(spacing:10,runSpacing:10,children:[_pill('FCR ${b.fcr.toStringAsFixed(2)}'),_pill('Feed ${b.feedKg.toStringAsFixed(1)} kg'),_pill('Mortality ${b.mortality}'),_pill('Weight ${b.sampleWeightKg.toStringAsFixed(2)} kg')]),const SizedBox(height:12),Row(children:[OutlinedButton.icon(onPressed:()=>_feed(context,b),icon:const Icon(Icons.add),label:const Text('Log feed')),OutlinedButton.icon(onPressed:()=>_mortality(context,b),icon:const Icon(Icons.remove_circle_outline),label:const Text('Mortality')),if(admin)TextButton(onPressed:()=>_weight(context,b),child:const Text('Update weight'))])]))]));}
 Widget _pill(String s)=>Chip(label:Text(s));
 Future<void> _add(BuildContext c)async{final name=TextEditingController(),house=TextEditingController(text:'House A'),birds=TextEditingController(text:'100');BirdType type=BirdType.broiler;final ok=await showDialog<bool>(context:c,builder:(d)=>StatefulBuilder(builder:(d,set)=>AlertDialog(title:const Text('Register flock'),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:name,decoration:const InputDecoration(labelText:'Batch name')),TextField(controller:house,decoration:const InputDecoration(labelText:'House')),TextField(controller:birds,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Initial birds')),DropdownButton<BirdType>(value:type,items:BirdType.values.map((v)=>DropdownMenuItem(value:v,child:Text(v.name))).toList(),onChanged:(v)=>set(()=>type=v!))]),actions:[TextButton(onPressed:()=>Navigator.pop(d,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(d,true),child:const Text('Create'))])));if(ok==true&&name.text.trim().isNotEmpty){final id=DateTime.now().microsecondsSinceEpoch.toString();store.flocks.add(FlockBatch(id:id,name:name.text.trim(),house:house.text,type:type,arrival:DateTime.now(),initialBirds:int.tryParse(birds.text)??1));for(final v in [('Newcastle',7),('Gumboro',14),('Newcastle booster',21),('Fowl Pox',42),('Fowl Typhoid',56)]){store.vaccines.add(VaccineTask(name:v.$1,day:v.$2,batchId:id));}await store.persist();onChanged();}}
 Future<void> _feed(BuildContext c,FlockBatch b)async{final bags=TextEditingController(text:'1');FeedType type=FeedType.grower;final ok=await showDialog<bool>(context:c,builder:(d)=>StatefulBuilder(builder:(d,set)=>AlertDialog(title:Text('Feed • ${b.name}'),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:bags,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Bags consumed (50kg each)')),DropdownButton<FeedType>(value:type,items:FeedType.values.map((v)=>DropdownMenuItem(value:v,child:Text(v.name))).toList(),onChanged:(v)=>set(()=>type=v!))]),actions:[TextButton(onPressed:()=>Navigator.pop(d,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(d,true),child:const Text('Save'))])));if(ok==true){b.feed.add(FeedEntry(date:DateTime.now(),type:type,bags:double.tryParse(bags.text)??0,kgPerBag:50));await store.persist();onChanged();}}
 Future<void> _mortality(BuildContext c,FlockBatch b)async{final n=TextEditingController(text:'1');final ok=await showDialog<bool>(context:c,builder:(d)=>AlertDialog(title:const Text('Record mortality'),content:TextField(controller:n,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Birds lost')),actions:[TextButton(onPressed:()=>Navigator.pop(d,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(d,true),child:const Text('Save'))]));if(ok==true){b.mortality=(b.mortality+(int.tryParse(n.text)??0)).clamp(0,b.initialBirds).toInt();await store.persist();onChanged();}}
 Future<void> _weight(BuildContext c,FlockBatch b)async{final n=TextEditingController(text:b.sampleWeightKg.toString());final ok=await showDialog<bool>(context:c,builder:(d)=>AlertDialog(title:const Text('Sample bird weight'),content:TextField(controller:n,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Average kg per bird')),actions:[TextButton(onPressed:()=>Navigator.pop(d,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(d,true),child:const Text('Save'))]));if(ok==true){b.sampleWeightKg=double.tryParse(n.text)??0;await store.persist();onChanged();}}
}
class EggsScreen extends StatelessWidget{const EggsScreen({super.key,required this.store,required this.onChanged});final FarmStore store;final VoidCallback onChanged;
 @override Widget build(BuildContext context){final birds=store.totalBirds;final intact=store.eggs.fold<int>(0,(s,e)=>s+e.intact*30);final rate=birds==0?0:intact/birds*100;return PageFrame(title:'Egg room ledger',subtitle:'Daily harvest, quality control and dispatch tracking',action:FilledButton.icon(onPressed:()=>_add(context),icon:const Icon(Icons.add),label:const Text('Record harvest')),child:Column(children:[GridView.count(crossAxisCount:2,shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),childAspectRatio:1.7,children:[Metric('Intact eggs','$intact',Icons.egg),Metric('Laying rate','${rate.toStringAsFixed(1)}%',Icons.trending_up,note:'Based on active birds')]),for(final e in store.eggs.reversed)Card(child:ListTile(leading:const Icon(Icons.inventory_2_outlined),title:Text('${e.intact} intact trays • ${e.trays} total'),subtitle:Text('${e.date.toLocal().toString().split(' ').first} • ${e.cracked} cracked • ${e.rejected} rejected')))]));}
 Future<void> _add(BuildContext c)async{final a=TextEditingController(text:'0'),b=TextEditingController(text:'0'),d=TextEditingController(text:'0');final ok=await showDialog<bool>(context:c,builder:(x)=>AlertDialog(title:const Text('Daily egg collection'),content:Column(mainAxisSize:MainAxisSize.min,children:[for(final item in [('Intact trays (30 eggs)',a),('Cracked eggs',b),('Rejected eggs',d)])TextField(controller:item.$2,keyboardType:TextInputType.number,decoration:InputDecoration(labelText:item.$1))]),actions:[TextButton(onPressed:()=>Navigator.pop(x,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(x,true),child:const Text('Save harvest'))]));if(ok==true){store.eggs.add(EggLog(date:DateTime.now(),intact:int.tryParse(a.text)??0,cracked:int.tryParse(b.text)??0,rejected:int.tryParse(d.text)??0));await store.persist();onChanged();}}
}
class VaccinesScreen extends StatelessWidget{const VaccinesScreen({super.key,required this.store,required this.onChanged});final FarmStore store;final VoidCallback onChanged;
 @override Widget build(BuildContext context){final tasks=store.vaccines.map((v){final matches=store.flocks.where((f)=>f.id==v.batchId);final b=matches.isEmpty?null:matches.first;final age=b?.ageDays??0;final status=v.completedAt!=null?'Done':age>v.day?'Overdue':age==v.day?'Due today':'Upcoming';return (v,b,status);}).toList();return PageFrame(title:'Health & biosecurity',subtitle:'Age-based vaccine milestones for every flock',child:Column(children:[for(final t in tasks)Card(child:ListTile(leading:Icon(t.$3=='Done'?Icons.verified:t.$3=='Overdue'?Icons.warning_amber:Icons.medical_services,color:t.$3=='Overdue'?Colors.red:Theme.of(context).colorScheme.primary),title:Text(t.$1.name,style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text('${t.$2?.name??'Batch'} • Day ${t.$1.day} • ${t.$3}'),trailing:t.$1.completedAt!=null?const Icon(Icons.check_circle,color:Colors.green):TextButton(onPressed:()=>_complete(t.$1),child:const Text('Complete'))))]));}
 Future<void> _complete(VaccineTask v)async{final i=store.vaccines.indexOf(v);store.vaccines[i]=VaccineTask(name:v.name,day:v.day,batchId:v.batchId,completedAt:DateTime.now());await store.persist();onChanged();}
}
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.store,
    required this.theme,
    required this.admin,
    required this.onTheme,
    required this.onRole,
  });

  final FarmStore store;
  final FarmTheme theme;
  final bool admin;
  final ValueChanged<FarmTheme> onTheme;
  final ValueChanged<bool> onRole;

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      title: 'Farm settings',
      subtitle: 'Workspace, access control and device storage',
      child: Column(
        children: [
          Card(
            child: Column(
              children: [
                const ListTile(
                  title: Text('Appearance'),
                  subtitle: Text('Choose your working environment'),
                  leading: Icon(Icons.palette_outlined),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Wrap(
                    spacing: 8,
                    children: [
                      for (final value in FarmTheme.values)
                        ChoiceChip(
                          label: Text(value.name),
                          selected: value == theme,
                          onSelected: (_) => onTheme(value),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Card(
            child: SwitchListTile(
              title: const Text('Farm Owner / Agronomist'),
              subtitle: Text(
                admin
                    ? 'Full reporting and configuration access'
                    : 'Field staff entry access',
              ),
              value: admin,
              onChanged: onRole,
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.storage),
              title: const Text('Local offline database'),
              subtitle: Text(
                '${store.flocks.length} flocks • '
                '${store.eggs.length} egg logs • '
                '${store.vaccines.length} vaccine tasks',
              ),
              trailing: const Chip(label: Text('Saved locally')),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.android),
              title: const Text('Android APK Center'),
              subtitle: const Text('Download the latest release build'),
              trailing: FilledButton(
                onPressed: () => _download(context),
                child: const Text('Download APK'),
              ),
            ),
          ),
          if (admin)
            Card(
              child: ListTile(
                leading: const Icon(Icons.file_download_outlined),
                title: const Text('Export farm snapshot'),
                subtitle: const Text(
                  'Copy a JSON backup of flock and egg records',
                ),
                onTap: () => _export(context),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _download(BuildContext context) async {
    const url =
        'https://github.com/kennedy-blip/soko-kuku/releases/latest/download/app-release.apk';
    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      await Clipboard.setData(const ClipboardData(text: url));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Download link copied to clipboard.')),
      );
    }
  }

  void _export(BuildContext context) {
    final data = jsonEncode({
      'flocks': store.flocks.map((flock) => flock.toJson()).toList(),
      'eggs': store.eggs.map((entry) => entry.toJson()).toList(),
      'vaccines': store.vaccines.map((task) => task.toJson()).toList(),
    });
    Clipboard.setData(ClipboardData(text: data));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Farm JSON snapshot copied to clipboard.')),
    );
  }
}
