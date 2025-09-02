if (sim_call_type==sim.syscb_init) then -- Função que inicializa os parâmetros e objetos necessários para a simulação
    steer_handle= sim.getObjectHandle('steer_joint')  -- Obtém o handle da junta de direção
    motor_handle= sim.getObjectHandle('motor_joint')  -- Obtém o handle da junta do motor
    fl_brake_handle= sim.getObjectHandle('fl_brake_joint')  -- Obtém o handle da junta do freio dianteiro esquerdo
    fr_brake_handle= sim.getObjectHandle('fr_brake_joint')  -- Obtém o handle da junta do freio dianteiro direito
    bl_brake_handle= sim.getObjectHandle('bl_brake_joint')  -- Obtém o handle da junta do freio traseiro esquerdo
    br_brake_handle= sim.getObjectHandle('br_brake_joint')  -- Obtém o handle da junta do freio traseiro direito
    
    -- raio da roda: 0.09
    -- base da roda: 0.6
    -- trilha da roda: 0.35
    -- taxa máxima de direção: 70 graus/segundo
    
    -- ângulo máximo de direção: 30 graus
    max_steer_angle=0.5235987  -- Define o ângulo máximo de direção em radianos
    -- torque máximo do motor
    motor_torque=60  -- Define o torque máximo do motor
    
    dVel=1  -- Incremento da velocidade
    dSteer=0.1  -- Incremento do ângulo de direção
    
    -- entrada de direção
    steer_angle=0  -- Inicializa o ângulo de direção
    -- entrada de velocidade
    motor_velocity=dVel*10  -- Inicializa a velocidade do motor
    -- entrada de freio
    brake_force=0  -- Inicializa a força do freio
end 

if (sim_call_type==sim.syscb_cleanup) then 
    -- Função de limpeza, pode ser usada para liberar recursos, mas está vazia neste exemplo, assim como estava no exercício anterior
end 

if (sim_call_type==sim.syscb_actuation) then -- Função para atualizar os parâmetros do veículo com base nas entradas do teclado e nas condições atuais
    steer_pos=sim.getJointPosition(steer_handle)  -- Obtém a posição atual da junta de direção
    bl_wheel_velocity=sim.getObjectFloatParameter(bl_brake_handle,2012)  -- Obtém a velocidade angular da roda traseira esquerda
    br_wheel_velocity=sim.getObjectFloatParameter(br_brake_handle,2012)  -- Obtém a velocidade angular da roda traseira direita
    rear_wheel_velocity=(bl_wheel_velocity+br_wheel_velocity)/2  -- Calcula a velocidade angular média das rodas traseiras
    linear_velocity=rear_wheel_velocity*0.09  -- Calcula a velocidade linear com base na velocidade angular e no raio da roda
    
    
    -- Lê as mensagens do teclado (certifique-se de que o foco está na janela principal, vista da cena):
    message,auxiliaryData=sim.getSimulatorMessage()

    while message~=-1 do  -- Loop enquanto houver mensagens
        if (message==sim.message_keypress) then  -- Verifica se a mensagem é uma tecla pressionada

            Msg="Tecla: "  -- Inicializa a mensagem de status
            Msg=Msg..auxiliaryData[1]  -- Adiciona o código da tecla pressionada à mensagem
            sim.addStatusbarMessage(Msg)  -- Adiciona a mensagem à barra de status

            if (auxiliaryData[1]==2007) then
                -- tecla para cima
                if (motor_velocity<dVel*9.99) then
                    motor_velocity=motor_velocity+dVel  -- Aumenta a velocidade do motor
                end
            end
            if (auxiliaryData[1]==2008) then
                -- tecla para baixo
                if (motor_velocity>-dVel*1.99) then
                    motor_velocity=motor_velocity-dVel  -- Diminui a velocidade do motor
                else
                    -- brake_force=100  -- Comentado: aplica força de freio
                end
            end
            if (auxiliaryData[1]==2009) then
                -- tecla para esquerda
                if (steer_angle<dSteer*4.99) then
                    steer_angle=steer_angle+dSteer  -- Aumenta o ângulo de direção para a esquerda
                end
            end
            if (auxiliaryData[1]==2010) then
                -- tecla para direita
                if (steer_angle>-dSteer*4.99) then
                    steer_angle=steer_angle-dSteer  -- Diminui o ângulo de direção para a direita
                end
            end
            if (auxiliaryData[1]==115) then
                -- tecla 's'
                motor_velocity=0.0  -- Para o motor
            end
        end
        message,auxiliaryData=sim.getSimulatorMessage()  -- Lê a próxima mensagem
    end
    
    if (math.abs(motor_velocity)<dVel*0.1) then
        brake_force=100  -- Aplica força de freio se a velocidade do motor for muito baixa
    else
        brake_force=0  -- Libera a força de freio
    end
    
    -- define o ângulo máximo de direção
    if (steer_angle> max_steer_angle) then
        steer_angle=max_steer_angle  -- Limita o ângulo de direção ao máximo permitido
    end
    if (steer_angle< -max_steer_angle) then
        steer_angle= -max_steer_angle  -- Limita o ângulo de direção ao mínimo permitido
    end
    sim.setJointTargetPosition(steer_handle, steer_angle)  -- Define a posição alvo da junta de direção
    
    -- freio e motor não podem ser aplicados ao mesmo tempo
    if(brake_force>0) then
        sim.setJointForce(motor_handle, 0)  -- Se o freio estiver ativado, desativa a força do motor
    else
        sim.setJointForce(motor_handle, motor_torque)  -- Define a força do motor
        sim.setJointTargetVelocity(motor_handle, motor_velocity)  -- Define a velocidade alvo do motor
    end
    
    sim.setJointForce(fr_brake_handle, brake_force)  -- Define a força de freio da roda dianteira direita
    sim.setJointForce(fl_brake_handle, brake_force)  -- Define a força de freio da roda dianteira esquerda
    sim.setJointForce(bl_brake_handle, brake_force)  -- Define a força de freio da roda traseira esquerda
    sim.setJointForce(br_brake_handle, brake_force)  -- Define a força de freio da roda traseira direita
end 
