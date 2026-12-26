local OsascoData = {}
OsascoData.SCALE = 3.0
OsascoData.Landmarks = {
	{id="largo_osasco",name="Largo de Osasco",short="Largo de Osasco",x=0,z=0,r=245,g=158,b=11},
	{id="estacao_osasco",name="Estação Osasco (CPTM)",short="Estação CPTM",x=87.6,z=-216,r=2,g=132,b=199},
	{id="calcadao",name="Calçadão (Rua Antônio Agú)",short="Calçadão",x=-389.4,z=714,r=234,g=88,b=12},
	{id="autonomistas",name="Av. dos Autonomistas",short="Autonomistas",x=193.5,z=3258.9,r=37,g=99,b=235},
	{id="catedral",name="Catedral de Santo Antônio",short="Catedral",x=-2064,z=3444.9,r=124,g=58,b=237},
	{id="prefeitura",name="Prefeitura de Osasco",short="Prefeitura",x=881.7,z=4156.5,r=15,g=118,b=110},
	{id="shopping_uniao",name="Shopping União de Osasco",short="Shopping União",x=3356.7,z=3240.6,r=219,g=39,b=119}
}
OsascoData.VehicleSpawns = {
	{x=175.5,z=48.9,rot=0.056,kind="hatch",r=220,g=38,b=38,road="Rua Dona Primitiva Vianco"},
	{x=-105.9,z=-111.3,rot=-1.382,kind="taxi",r=250,g=204,b=21,road="Avenida João Batista"},
	{x=-146.1,z=830.7,rot=-1.96,kind="sedan",r=37,g=99,b=235,road="Rua Antônio Benedito Coutinho"},
	{x=221.7,z=3254.7,rot=-1.89,kind="pickup",r=248,g=250,b=252,road="Avenida dos Autonomistas"},
	{x=687,z=3363.6,rot=-1.825,kind="hatch",r=13,g=148,b=136,road="Avenida dos Autonomistas"},
	{x=-1945.8,z=3369.3,rot=2.511,kind="sedan",r=71,g=85,b=105,road="Rua da Saudade"},
	{x=718.8,z=3952.2,rot=-0.044,kind="pickup",r=234,g=88,b=12,road="Rua Narciso Sturlini"},
	{x=3385.8,z=2491.5,rot=1.292,kind="hatch",r=79,g=70,b=229,road="Avenida Hilário Pereira de Souza"}
}
OsascoData.KeyRoads = {
	{4098.3,5384.1,3213.9,4691.4,"Avenida dos Autonomistas",0},
	{45,3194.7,202.2,750.3,"Rua Dona Primitiva Vianco",0},
	{-13.5,-12.6,-560.4,1042.2,"Rua Antônio Agú (Calçadão)",1},
	{-770.7,1428.9,-1414.2,2717.1,"Rua Antônio Agú",0},
	{1011,3370.5,976.5,3543.9,"Avenida Bussocaba",0},
	{738.3,3516,731.7,3659.7,"Rua Narciso Sturlini",0},
	{-2589.6,273,-1766.7,926.1,"Avenida Marechal Rondon",0},
	{-693.3,2945.4,-1841.7,2208.6,"Avenida dos Autonomistas",0},
	{586.5,3406.8,1724.7,3804,"Avenida dos Autonomistas",0},
	{1335.3,1579.5,3171,2385.9,"Avenida Hilário Pereira de Souza",0},
	{-1597.8,5324.1,-1564.5,3414,"Avenida Santo Antônio",0},
	{-27.6,-162.6,-1333.8,72,"Avenida João Batista",0},
	{-13.5,-12.6,-140.4,-104.7,"Largo de Osasco",1},
	{-13.5,-12.6,167.1,130.2,"Largo de Osasco",1},
	{7.2,-205.5,-27.6,-162.6,"Praça Antônio Menck",0},
	{240.3,177.6,471.6,361.5,"Praça Antônio Menck",0},
	{68.4,-90.9,240.3,177.6,"Rua Dona Primitiva Vianco",0},
	{1032.6,3768,1230.3,5460,"Avenida Lázaro de Mello Brandão",0},
	{-1157.7,-950.1,-27.6,-162.6,"Rua da Estação",0},
	{38.4,3227.7,586.5,3406.8,"Avenida dos Autonomistas",0},
	{2381.7,4078.5,3999,5341.8,"Avenida dos Autonomistas",0},
	{-2373.9,3596.4,-1891.5,3246.6,"Rua da Saudade",0},
	{199.5,1500.3,514.8,2421.3,"Rua Pedro Fioretti",0},
	{868.8,1215,933.9,1653,"Avenida Maria Campos",0},
	{636.9,-421.5,828.3,914.4,"Viaduto Dona Ignês Colino",0}
}
OsascoData.Missions = {
	{id="dogao_estacao",title="Dogão da Estação",reward=180,steps={
		{landmark="largo_osasco",ox=0,oz=42,short="Dogão",text="Pegue o dogão completo com purê no Largo de Osasco",kind="pickup",radius=36},
		{landmark="calcadao",ox=0,oz=0,short="Calçadão",text="Entregue o dogão quentinho no meio do Calçadão (R. Antônio Agú)",kind="deliver",radius=58}
	}},
	{id="encomenda_calcadao",title="Encomenda no Calçadão",reward=260,steps={
		{landmark="calcadao",ox=0,oz=0,short="Retirada",text="Retire a encomenda urgente na galeria da Rua Antônio Agú",kind="pickup",radius=58},
		{landmark="catedral",ox=0,oz=55,short="Catedral",text="Leve a encomenda até a Catedral de Santo Antônio",kind="deliver",radius=82}
	}},
	{id="entrega_autonomistas",title="Entrega na Autonomistas",reward=340,steps={
		{landmark="prefeitura",ox=0,oz=-72,short="Prefeitura",text="Pegue os documentos na Prefeitura de Osasco",kind="pickup",radius=80},
		{landmark="autonomistas",ox=0,oz=0,short="Autonomistas",text="Entregue no eixo comercial da Av. dos Autonomistas",kind="deliver",radius=80}
	}},
	{id="corrida_shopping",title="Corrida pro Shopping União",reward=450,steps={
		{landmark="estacao_osasco",ox=0,oz=56,short="Estação CPTM",text="Pegue o passageiro na saída da Estação Osasco (CPTM)",kind="pickup",radius=72},
		{landmark="shopping_uniao",ox=-60,oz=-60,short="Shopping União",text="Leve até o Shopping União de Osasco",kind="deliver",radius=92}
	}}
}
function OsascoData.GetLandmark(id)
	for _, lm in ipairs(OsascoData.Landmarks) do if lm.id == id then return lm end end
	return OsascoData.Landmarks[1]
end
function OsascoData.GetNearestStreet(x, z)
	local bestName, bestD2 = "Largo de Osasco", math.huge
	for _, s in ipairs(OsascoData.KeyRoads) do
		local ax, az, bx, bz = s[1], s[2], s[3], s[4]
		local vx, vz = bx - ax, bz - az
		local len2 = vx * vx + vz * vz
		local t = len2 > 1 and math.clamp(((x - ax) * vx + (z - az) * vz) / len2, 0, 1) or 0
		local cx, cz = ax + vx * t, az + vz * t
		local d2 = (x - cx) * (x - cx) + (z - cz) * (z - cz)
		if d2 < bestD2 then bestD2 = d2 bestName = s[5] end
	end
	local nb = "Centro"
	if x > 1400 then nb = "Vila Yara" elseif x < -1400 then nb = "Bela Vista" elseif z > 2000 then nb = "Centro Sul" end
	return bestName, nb
end
return OsascoData
