from sklearn.metrics.pairwise import cosine_similarity
from pathlib import Path
import json
rows=[['Air Max','Rouge',130,'Running'],['Zoom','Corail',160,'Running'],['Air Force','Gris',110,'Lifestyle'],['Zoom','Blanc',115,'Running'],['Jordan Low','Marine',150,'Basket'],['Jordan Low','Gris',150,'Basket'],['Jordan Low','Orange',150,'Basket'],['Jordan Mid','Vert',190,'Basket']]
features=[[int(r[0]==m) for m in sorted(set(a[0] for a in rows))]+[1.3*int(r[3]==m) for m in sorted(set(a[3] for a in rows))]+[int(c==k) for k in range(4)]+[(r[2]-100)/100,(200-r[2])/100] for r,c in zip(rows,[0,0,1,1,2,1,0,3])]
Path('lib/catalog.dart').write_text('const items = '+json.dumps(rows)+';\nconst sim = '+json.dumps(cosine_similarity(features).round(5).tolist())+';\n')
