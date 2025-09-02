function sysCall_init() -- Função para inicializar os parâmetros e os objetivos necessários para a simulação
    local robot=sim.getObject('.')  -- Obtém o objeto associado ao robô
    local obstacles=sim.createCollection(0)  -- Cria uma coleção de objetos para representar obstáculos
    sim.addItemToCollection(obstacles,sim.handle_all,-1,0)  -- Adiciona todos os objetos à coleção de obstáculos
    sim.addItemToCollection(obstacles,sim.handle_tree,robot,1)  -- Adiciona o robô e seus filhos à coleção de obstáculos
    usensors={}  -- Cria uma tabela para armazenar os sensores ultrassônicos
    for i=1,16,1 do  -- Loop para inicializar 16 sensores ultrassônicos
        usensors[i]=sim.getObject("./ultrasonicSensor",{index=i-1})  -- Obtém cada sensor ultrassônico
        sim.setObjectInt32Param(usensors[i],sim.proxintparam_entity_to_detect,obstacles)  -- Define os obstáculos para os sensores detectarem
    end
    
    motorLeft=sim.getObject("./leftMotor")  -- Obtém o objeto do motor esquerdo
    motorRight=sim.getObject("./rightMotor")  -- Obtém o objeto do motor direito
    noDetectionDist=0.5  -- Define a distância sem detecção
    maxDetectionDist=0.2  -- Define a distância máxima de detecção
    detect={0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0}  -- Inicializa a tabela de detecção para os sensores
    braitenbergL={-0.2,-0.4,-0.6,-0.8,-1,-1.2,-1.4,-1.6, 0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0}  -- Pesos de Braitenberg para o motor esquerdo
    braitenbergR={-1.6,-1.4,-1.2,-1,-0.8,-0.6,-0.4,-0.2, 0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0}  -- Pesos de Braitenberg para o motor direito
    v0=2  -- Velocidade inicial dos motores
end

-- Este é um programa de navegação muito simples de exemplo, que evita obstáculos usando o algoritmo de Braitenberg


function sysCall_cleanup() 
    -- Função de limpeza, pode ser usada para liberar recursos, mas está vazia neste exemplo
end 

function sysCall_actuation() -- Função para atualizar a velocidade dos motores com base nos valores de detecção dos sensores
    for i=1,16,1 do  -- Loop para verificar os 16 sensores ultrassônicos
        res,dist=sim.readProximitySensor(usensors[i])  -- Lê o valor do sensor ultrassônico
        if (res>0) and (dist<noDetectionDist) then  -- Verifica se o sensor detectou um obstáculo dentro da distância de não detecção
            if (dist<maxDetectionDist) then  -- Ajusta a distância para a distância máxima de detecção se estiver muito perto
                dist=maxDetectionDist
            end
            detect[i]=1-((dist-maxDetectionDist)/(noDetectionDist-maxDetectionDist))  -- Calcula o valor de detecção normalizado
        else
            detect[i]=0  -- Se não detectar nada, o valor de detecção é zero
        end
    end
    
    vLeft=v0  -- Inicializa a velocidade do motor esquerdo
    vRight=v0  -- Inicializa a velocidade do motor direito
    
    for i=1,16,1 do  -- Loop para ajustar as velocidades dos motores com base nos valores de detecção
        vLeft=vLeft+braitenbergL[i]*detect[i]  -- Ajusta a velocidade do motor esquerdo usando o peso de Braitenberg
        vRight=vRight+braitenbergR[i]*detect[i]  -- Ajusta a velocidade do motor direito usando o peso de Braitenberg
    end
    
    sim.setJointTargetVelocity(motorLeft,vLeft)  -- Define a velocidade alvo do motor esquerdo
    sim.setJointTargetVelocity(motorRight,vRight)  -- Define a velocidade alvo do motor direito
end 
