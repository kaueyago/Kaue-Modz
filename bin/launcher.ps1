# Kauê Modz Launcher (build baseada no StivenLVDK, de Stiven Melo - creditos na aba Sobre) - escolhe console, gerador de quadros, multiplicador e preset, e abre o jogo.
# Aberto por "Kauê Modz Launcher.exe". Escreve so: data\7952987A\settings.ini (frame_generator e
# frame_generation), bin\sm86\dlssg_sm86.ini (Preset) e bin\launcher.json (ultimas escolhas).
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
$ErrorActionPreference = 'Stop'
$bin  = $PSScriptRoot
$here = Split-Path -Parent $bin
$settingsIni = Join-Path $here 'data\7952987A\settings.ini'
$sm86Ini     = Join-Path $bin 'sm86\dlssg_sm86.ini'
$stateFile   = Join-Path $bin 'launcher.json'
$appVersion  = '1.1-beta'   # v1.1 beta (prerelease): a v1.0 continua sendo a estavel; tag v1.1-beta no GitHub
$appVersionLabel = '1.1 beta'
$releasesUrl = 'https://github.com/kaueyago/Kaue-Modz/releases/latest'
$updateApiUrl = 'https://api.github.com/repos/kaueyago/Kaue-Modz/releases/latest'
$xUrl = 'https://x.com/eukaueyago'
$youtubeUrl = 'https://www.youtube.com/@eukaueyago'

$state = @{ console = 'S'; mode = 'dlss'; mult = '4x'; preset = 'A'; controlScheme = 'pc' }
if (Test-Path $stateFile) {
    try { (Get-Content $stateFile -Raw | ConvertFrom-Json).PSObject.Properties | ForEach-Object { $state[$_.Name] = $_.Value } } catch {}
}

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Kauê Modz" Width="1600" Height="900" MinWidth="1024" MinHeight="620" WindowStartupLocation="CenterScreen"
        WindowStyle="None" ResizeMode="CanResize" Background="#0B0B0F" BorderBrush="#2A2A36" BorderThickness="1"
        FontFamily="Segoe UI" Foreground="#F2F2F5">
  <!-- ETAPA 40: visual no estilo do launcher do VODKA (trilho lateral, cabecalho de pagina, cartoes planos,
       barra de acao embaixo), nas cores do Kauê Modz (preto e vermelho). As opcoes e as recomendacoes sao as mesmas de antes. -->
  <Window.Resources>
    <SolidColorBrush x:Key="Pink" Color="#E10600"/>
    <SolidColorBrush x:Key="PinkSoft" Color="#FF4D4D"/>
    <SolidColorBrush x:Key="Bg" Color="#0B0B0F"/>
    <SolidColorBrush x:Key="Elev" Color="#121218"/>
    <SolidColorBrush x:Key="Card" Color="#181212"/>
    <SolidColorBrush x:Key="Line" Color="#2A2A36"/>
    <SolidColorBrush x:Key="Muted" Color="#A3A3B5"/>
    <SolidColorBrush x:Key="Subtle" Color="#7C7C8E"/>

    <Style x:Key="CardOption" TargetType="RadioButton">
      <Setter Property="Foreground" Value="#F2F2F5"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Margin" Value="0,0,10,10"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="RadioButton">
            <Border x:Name="b" Background="#1A1A20" BorderBrush="#26262E" BorderThickness="1" CornerRadius="10" Padding="16,13">
              <ContentPresenter/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="BorderBrush" Value="#5A1A1A"/></Trigger>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="b" Property="BorderBrush" Value="#E10600"/>
                <Setter TargetName="b" Property="Background" Value="#3D0F16"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False"><Setter TargetName="b" Property="Opacity" Value="0.35"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style x:Key="Pill" TargetType="RadioButton" BasedOn="{StaticResource CardOption}">
      <Setter Property="Margin" Value="0,0,8,0"/>
      <Setter Property="MinWidth" Value="56"/>
      <Setter Property="HorizontalContentAlignment" Value="Center"/>
    </Style>

    <!-- ETAPA 104: chave Ligada / Desligada da geracao de quadros -->
    <Style x:Key="Switch" TargetType="RadioButton">
      <Setter Property="Foreground" Value="#A3A3B5"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="RadioButton">
            <Border x:Name="b" Background="Transparent" CornerRadius="5" Padding="12,4">
              <ContentPresenter/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter Property="Foreground" Value="#F2F2F5"/></Trigger>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="b" Property="Background" Value="#E10600"/>
                <Setter Property="Foreground" Value="#0B0B0F"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <!-- item do trilho lateral -->
    <Style x:Key="Nav" TargetType="RadioButton">
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Foreground" Value="#A3A3B5"/>
      <Setter Property="Margin" Value="0,0,0,4"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="RadioButton">
            <Grid>
              <Border x:Name="b" Background="Transparent" CornerRadius="8" Padding="10,0" Height="36">
                <ContentPresenter/>
              </Border>
              <Border x:Name="bar" Width="3" HorizontalAlignment="Left" Margin="0,8" CornerRadius="2" Background="#E10600" Visibility="Hidden"/>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Background" Value="#1C1C22"/></Trigger>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="b" Property="Background" Value="#26262E"/>
                <Setter TargetName="bar" Property="Visibility" Value="Visible"/>
                <Setter Property="Foreground" Value="#F2F2F5"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style x:Key="Section" TargetType="TextBlock">
      <Setter Property="Foreground" Value="{StaticResource Subtle}"/>
      <Setter Property="FontSize" Value="11"/>
      <Setter Property="FontWeight" Value="Bold"/>
      <Setter Property="Margin" Value="0,2,0,10"/>
    </Style>
    <Style x:Key="Title" TargetType="TextBlock">
      <Setter Property="FontSize" Value="15"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
    </Style>
    <Style x:Key="Hint" TargetType="TextBlock">
      <Setter Property="Foreground" Value="{StaticResource Muted}"/>
      <Setter Property="FontSize" Value="12.5"/>
      <Setter Property="TextWrapping" Value="Wrap"/>
      <Setter Property="Margin" Value="0,3,0,0"/>
    </Style>
    <Style x:Key="Panel" TargetType="Border">
      <Setter Property="Background" Value="#1A1A20"/>
      <Setter Property="BorderBrush" Value="{StaticResource Line}"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="CornerRadius" Value="12"/>
      <Setter Property="Padding" Value="20,18,12,10"/>
      <Setter Property="Margin" Value="0,0,0,14"/>
    </Style>
    <Style x:Key="Badge" TargetType="Border">
      <Setter Property="Background" Value="#E10600"/>
      <Setter Property="CornerRadius" Value="5"/>
      <Setter Property="Padding" Value="6,1"/>
      <Setter Property="VerticalAlignment" Value="Center"/>
    </Style>

    <!-- ETAPA 72: barrinha vermelha de rolagem (Jogar e Correcoes realizadas); a rodinha do mouse continua rolando -->
    <Style x:Key="PinkBar" TargetType="ScrollBar">
      <Setter Property="Width" Value="6"/>
      <Setter Property="MinWidth" Value="6"/>
      <Setter Property="Margin" Value="0,6,6,8"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ScrollBar">
            <Border Background="#22E10600" CornerRadius="3">
              <Track x:Name="PART_Track" IsDirectionReversed="True">
                <Track.Thumb>
                  <Thumb>
                    <Thumb.Template>
                      <ControlTemplate TargetType="Thumb">
                        <Border x:Name="T" Background="#E10600" CornerRadius="3" MinHeight="40"/>
                        <ControlTemplate.Triggers>
                          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="T" Property="Background" Value="#FF4D4D"/></Trigger>
                          <Trigger Property="IsDragging" Value="True"><Setter TargetName="T" Property="Background" Value="#FF4D4D"/></Trigger>
                        </ControlTemplate.Triggers>
                      </ControlTemplate>
                    </Thumb.Template>
                  </Thumb>
                </Track.Thumb>
              </Track>
            </Border>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="Btn" TargetType="Button">
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Foreground" Value="#F2F2F5"/>
      <Setter Property="FontSize" Value="13"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="b" Background="#26262E" BorderBrush="#2E2E38" BorderThickness="1" CornerRadius="8" Padding="14,8">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="BorderBrush" Value="#E10600"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="WinBtn" TargetType="Button">
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Foreground" Value="#A3A3B5"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="b" Background="Transparent" Width="46" Height="34">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Background" Value="#241A20"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style x:Key="Toggle" TargetType="CheckBox">
      <Setter Property="Cursor" Value="Hand"/><Setter Property="VerticalAlignment" Value="Center"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="CheckBox">
        <Border x:Name="track" Width="42" Height="22" CornerRadius="11" Background="#3A3A42">
          <Ellipse x:Name="knob" Width="16" Height="16" Fill="#FFFFFF" HorizontalAlignment="Left" Margin="3,0,0,0"/>
        </Border>
        <ControlTemplate.Triggers>
          <Trigger Property="IsChecked" Value="True">
            <Setter TargetName="track" Property="Background" Value="#E10600"/>
            <Setter TargetName="knob" Property="HorizontalAlignment" Value="Right"/>
            <Setter TargetName="knob" Property="Margin" Value="0,0,3,0"/>
          </Trigger>
          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="track" Property="Opacity" Value="0.85"/></Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>

    <Style x:Key="DarkComboItem" TargetType="ComboBoxItem">
      <Setter Property="Foreground" Value="#F2F2F5"/><Setter Property="Background" Value="#16161D"/>
      <Setter Property="Padding" Value="12,9"/><Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="ComboBoxItem">
        <Border x:Name="b" Background="{TemplateBinding Background}" Padding="{TemplateBinding Padding}" CornerRadius="6" Margin="4,2"><ContentPresenter/></Border>
        <ControlTemplate.Triggers>
          <Trigger Property="IsHighlighted" Value="True"><Setter TargetName="b" Property="Background" Value="#3D0F16"/></Trigger>
          <Trigger Property="IsSelected" Value="True"><Setter TargetName="b" Property="Background" Value="#5A1018"/><Setter Property="Foreground" Value="#FFFFFF"/></Trigger>
        </ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style x:Key="DarkCombo" TargetType="ComboBox">
      <Setter Property="Foreground" Value="#F2F2F5"/><Setter Property="Background" Value="#1A1A20"/>
      <Setter Property="BorderBrush" Value="#2E2E38"/><Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Height" Value="40"/><Setter Property="ItemContainerStyle" Value="{StaticResource DarkComboItem}"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="ComboBox">
        <Grid>
          <ToggleButton x:Name="Toggle" Focusable="False" ClickMode="Press" IsChecked="{Binding IsDropDownOpen, Mode=TwoWay, RelativeSource={RelativeSource TemplatedParent}}">
            <ToggleButton.Template><ControlTemplate TargetType="ToggleButton">
              <Border x:Name="b" Background="#1A1A20" BorderBrush="#2E2E38" BorderThickness="1" CornerRadius="8"/>
              <ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="BorderBrush" Value="#E10600"/></Trigger>
              <Trigger Property="IsChecked" Value="True"><Setter TargetName="b" Property="BorderBrush" Value="#E10600"/><Setter TargetName="b" Property="Background" Value="#241016"/></Trigger></ControlTemplate.Triggers>
            </ControlTemplate></ToggleButton.Template>
          </ToggleButton>
          <ContentPresenter IsHitTestVisible="False" Content="{TemplateBinding SelectionBoxItem}" ContentTemplate="{TemplateBinding SelectionBoxItemTemplate}" Margin="12,0,36,0" VerticalAlignment="Center"/>
          <Path IsHitTestVisible="False" Data="M0,0 L5,6 L10,0" Stroke="#FF4D4D" StrokeThickness="2" HorizontalAlignment="Right" VerticalAlignment="Center" Margin="0,0,14,0"/>
          <Popup x:Name="Popup" Placement="Bottom" IsOpen="{TemplateBinding IsDropDownOpen}" AllowsTransparency="True" Focusable="False" PopupAnimation="Slide">
            <Border Background="#16161D" BorderBrush="#5A1A1A" BorderThickness="1" CornerRadius="10" Padding="4" MinWidth="{Binding ActualWidth, RelativeSource={RelativeSource TemplatedParent}}" MaxHeight="320">
              <ScrollViewer><ItemsPresenter/></ScrollViewer>
            </Border>
          </Popup>
        </Grid>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
  </Window.Resources>

  <Grid>
    <Grid.RowDefinitions>
      <RowDefinition Height="36"/>
      <RowDefinition Height="*"/>
      <RowDefinition Height="Auto"/>
    </Grid.RowDefinitions>
    <Grid.ColumnDefinitions>
      <ColumnDefinition Width="240"/>
      <ColumnDefinition Width="*"/>
    </Grid.ColumnDefinitions>

    <!-- barra de titulo estilo AmericasLauncher: atualizacao a esquerda, titulo no centro, janela a direita -->
    <Grid x:Name="TitleBar" Grid.Row="0" Grid.ColumnSpan="2" Background="#0E0E12" Height="36">
      <Border BorderBrush="{StaticResource Line}" BorderThickness="0,0,0,1"/>
      <Button x:Name="UpdateBox" Cursor="Hand" Visibility="Collapsed" HorizontalAlignment="Left" VerticalAlignment="Center" Margin="12,0,0,0">
        <Button.Template><ControlTemplate TargetType="Button">
          <TextBlock Text="{TemplateBinding Tag}" Foreground="#FFC53D" FontWeight="SemiBold" FontSize="12.5"/>
        </ControlTemplate></Button.Template>
      </Button>
      <StackPanel Orientation="Horizontal" HorizontalAlignment="Center" VerticalAlignment="Center">
        <TextBlock Text="KM" FontWeight="Black" FontSize="12" Foreground="#E10600" Margin="0,0,8,0"/>
        <TextBlock Text="Kauê Modz" FontWeight="SemiBold" FontSize="13"/><TextBlock Text=" - Início" Foreground="{StaticResource Muted}" FontSize="13"/>
      </StackPanel>
      <StackPanel Orientation="Horizontal" HorizontalAlignment="Right">
        <Button x:Name="BtnMin" Style="{StaticResource WinBtn}"><TextBlock Text="&#x2014;" FontSize="12"/></Button>
        <Button x:Name="BtnMax" Style="{StaticResource WinBtn}"><TextBlock Text="&#x25A1;" FontSize="12"/></Button>
        <Button x:Name="BtnClose" Style="{StaticResource WinBtn}"><TextBlock Text="&#x2715;" FontSize="12"/></Button>
      </StackPanel>
    </Grid>

    <!-- trilho lateral estilo AmericasLauncher -->
    <Border x:Name="Rail" Grid.Row="1" Grid.Column="0" BorderBrush="{StaticResource Line}" BorderThickness="0,0,1,0"><Border.Background><LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#1A0E12" Offset="0"/><GradientStop Color="#0B0B0F" Offset="1"/></LinearGradientBrush></Border.Background>
      <Grid Margin="10,14,10,12">
        <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
        <Grid Grid.Row="0" Margin="4,0,2,14">
          <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
          <Image x:Name="LogoImg" Height="48" Width="48" Stretch="Uniform" HorizontalAlignment="Left" VerticalAlignment="Center" RenderOptions.BitmapScalingMode="HighQuality"/>
          <StackPanel Grid.Column="1" Margin="8,0,0,0" VerticalAlignment="Center">
            <TextBlock Text="Kauê Modz" FontSize="15" FontWeight="SemiBold"/>
            <TextBlock FontSize="11" Foreground="{StaticResource Subtle}"><Run Text="v"/><Run x:Name="VerRun" Text=""/></TextBlock>
          </StackPanel>
        </Grid>
        <Border Grid.Row="0" BorderBrush="{StaticResource Line}" BorderThickness="0,0,0,1" Margin="0,0,0,-2" VerticalAlignment="Bottom"/>
        <StackPanel Grid.Row="1">
          <TextBlock Text="Geral" FontSize="11.5" FontWeight="SemiBold" Foreground="{StaticResource Subtle}" Margin="10,16,0,6"/>
          <RadioButton x:Name="NavPlay" GroupName="nav" Style="{StaticResource Nav}" IsChecked="True">
            <StackPanel Orientation="Horizontal" VerticalAlignment="Center"><TextBlock Text="&#x2302;" FontSize="14" Width="26" Foreground="{StaticResource Muted}" VerticalAlignment="Center"/><TextBlock Text="Início" FontSize="14" FontWeight="SemiBold" VerticalAlignment="Center"/></StackPanel>
          </RadioButton>
          <RadioButton x:Name="NavFixes" GroupName="nav" Style="{StaticResource Nav}" >
            <StackPanel Orientation="Horizontal" VerticalAlignment="Center"><TextBlock Text="&#x25A4;" FontSize="14" Width="26" Foreground="{StaticResource Muted}" VerticalAlignment="Center"/><TextBlock Text="Correções" FontSize="14" FontWeight="SemiBold" VerticalAlignment="Center"/></StackPanel>
          </RadioButton>
          <TextBlock Text="Jogar" FontSize="11.5" FontWeight="SemiBold" Foreground="{StaticResource Subtle}" Margin="10,16,0,6"/>
          <RadioButton x:Name="NavGraphics" GroupName="nav" Style="{StaticResource Nav}" >
            <StackPanel Orientation="Horizontal" VerticalAlignment="Center"><TextBlock Text="&#x25B6;" FontSize="14" Width="26" Foreground="{StaticResource Muted}" VerticalAlignment="Center"/><TextBlock Text="Gráficos Avançados" FontSize="14" FontWeight="SemiBold" VerticalAlignment="Center"/></StackPanel>
          </RadioButton>
          <RadioButton x:Name="NavMods" GroupName="nav" Style="{StaticResource Nav}" Margin="26,0,0,2">
            <StackPanel Orientation="Horizontal" VerticalAlignment="Center"><TextBlock Text="Mods" FontSize="13.5" FontWeight="SemiBold" VerticalAlignment="Center"/><Border Background="#E10600" CornerRadius="4" Padding="6,1" Margin="8,0,0,0" VerticalAlignment="Center"><TextBlock Text="Novo" FontSize="10" FontWeight="Bold" Foreground="#FFFFFF"/></Border></StackPanel>
          </RadioButton>
          <TextBlock Text="Biblioteca" FontSize="11.5" FontWeight="SemiBold" Foreground="{StaticResource Subtle}" Margin="10,16,0,6"/>
          <RadioButton x:Name="NavGuide" GroupName="nav" Style="{StaticResource Nav}" >
            <StackPanel Orientation="Horizontal" VerticalAlignment="Center"><TextBlock Text="&#x2691;" FontSize="14" Width="26" Foreground="{StaticResource Muted}" VerticalAlignment="Center"/><TextBlock Text="Orientações" FontSize="14" FontWeight="SemiBold" VerticalAlignment="Center"/></StackPanel>
          </RadioButton>
          <TextBlock Text="Mais" FontSize="11.5" FontWeight="SemiBold" Foreground="{StaticResource Subtle}" Margin="10,16,0,6"/>
          <RadioButton x:Name="NavAbout" GroupName="nav" Style="{StaticResource Nav}" >
            <StackPanel Orientation="Horizontal" VerticalAlignment="Center"><TextBlock Text="&#x2139;" FontSize="14" Width="26" Foreground="{StaticResource Muted}" VerticalAlignment="Center"/><TextBlock Text="Sobre e créditos" FontSize="14" FontWeight="SemiBold" VerticalAlignment="Center"/></StackPanel>
          </RadioButton>
        </StackPanel>
        <StackPanel Grid.Row="2">
          <Button x:Name="BtnServer" Cursor="Hand" Margin="0,0,0,10">
            <Button.Template><ControlTemplate TargetType="Button">
              <Border x:Name="b" Background="#1A0D0D" BorderBrush="#3A1212" BorderThickness="1" CornerRadius="8" Padding="10,7">
                <StackPanel Orientation="Horizontal"><TextBlock Text="&#x2665;" Foreground="#E10600" FontSize="13" Margin="0,0,8,0" VerticalAlignment="Center"/><StackPanel><TextBlock Text="Siga-nos no X" Foreground="#FFFFFF" FontWeight="SemiBold" FontSize="13"/><TextBlock Text="@eukaueyago" Foreground="#A3A3B5" FontSize="11"/></StackPanel></StackPanel>
              </Border>
              <ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Background" Value="#2A0D0D"/></Trigger></ControlTemplate.Triggers>
            </ControlTemplate></Button.Template>
          </Button>
        </StackPanel>
      </Grid>
    </Border>

    <!-- area principal -->
    <Grid Grid.Row="1" Grid.Column="1">
      <Grid.RowDefinitions><RowDefinition Height="*"/></Grid.RowDefinitions>


      <!-- pagina Jogar -->
      <ScrollViewer x:Name="PagePlay" Grid.Row="0" VerticalScrollBarVisibility="Auto" Padding="34,0,12,10">
        <ScrollViewer.Resources><Style TargetType="ScrollBar" BasedOn="{StaticResource PinkBar}"/></ScrollViewer.Resources>
        <StackPanel>
          <Border CornerRadius="12" Height="300" Margin="0,14,12,22" BorderBrush="#5A1A1A" BorderThickness="1" ClipToBounds="True" Background="#120608">
            <Grid>
              <Image x:Name="HeroImg" Stretch="UniformToFill"/>
              <Border><Border.Background><LinearGradientBrush StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#E60B0B0F" Offset="0"/><GradientStop Color="#660B0B0F" Offset="0.45"/><GradientStop Color="#000B0B0F" Offset="1"/></LinearGradientBrush></Border.Background></Border>
              <Grid Margin="28,22,28,26">
                <Grid VerticalAlignment="Bottom"><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
                  <StackPanel VerticalAlignment="Bottom">
                    <TextBlock Text="KAUÊ MODZ" FontSize="13" FontWeight="Bold" Foreground="#FF4D4D"/>
                    <TextBlock Text="Jogar rápido" FontSize="34" FontWeight="Bold" Margin="0,4,0,0"/>
                    <TextBlock Text="Larp + VODKA 0.7.3 · v1.1 beta · Frame Gen até 6x · mods e saves em um só lugar" FontSize="12.5" Foreground="#D8D8E2" Margin="0,6,0,0"/>
                  </StackPanel>
                  <Button x:Name="BtnPlayHero" Grid.Column="1" Cursor="Hand" VerticalAlignment="Bottom"><Button.Template><ControlTemplate TargetType="Button"><Border x:Name="b" Background="#E10600" CornerRadius="8" Padding="34,13"><TextBlock Text="&#x25B6;  JOGAR" FontSize="15" FontWeight="Bold" Foreground="#FFFFFF"/></Border><ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Background" Value="#FF2A2A"/></Trigger></ControlTemplate.Triggers></ControlTemplate></Button.Template></Button>
                </Grid>
              </Grid>
            </Grid>
          </Border>
          <TextBlock x:Name="PlayHint" Style="{StaticResource Hint}" FontSize="13" Margin="0,4,0,20" Text="Feito para RTX séries 2000/3000/4000/5000, com suporte experimental a AMD. Escolha como jogar e clique em JOGAR. O F10 dentro do jogo ajusta o resto na hora."/>
          <!-- ETAPA 74: aviso para placas que nao sao NVIDIA (o VODKA nao da suporte) -->
          <Border x:Name="GpuWarn" Background="#2A0D0D" BorderBrush="#E10600" BorderThickness="1" CornerRadius="12" Padding="16,12" Margin="0,0,0,14" Visibility="Collapsed">
            <StackPanel>
              <TextBlock x:Name="GpuWarnTitle" Text="Sua placa de vídeo não é suportada" FontSize="15" FontWeight="SemiBold" Foreground="#FF4D4D"/>
              <TextBlock x:Name="GpuWarnText" Style="{StaticResource Hint}" FontSize="13"/>
              <TextBlock x:Name="GpuWarnMore" Style="{StaticResource Hint}" FontSize="13"><Run Text="Outras versões do Larp, por placa: "/><Hyperlink x:Name="GpuWarnLink" NavigateUri="https://github.com/larpcity/larp/releases" Foreground="#FF4D4D">github.com/larpcity/larp/releases</Hyperlink></TextBlock>
            </StackPanel>
          </Border>

          <!-- ETAPA 95: teclas dentro do jogo. O F9 tem tres toques nos dois nucleos: FPS, painel completo, desligado -->
          <Border Background="#120D0D" BorderBrush="#2E1414" BorderThickness="1" CornerRadius="12" Padding="14,10" Margin="0,0,0,14">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="1.15*"/></Grid.ColumnDefinitions>
              <Border Background="#241A20" BorderBrush="#E10600" BorderThickness="1" CornerRadius="5" Padding="9,3" VerticalAlignment="Center" Margin="0,0,12,0"><TextBlock Text="F10" FontSize="13" FontWeight="Bold" Foreground="#FF4D4D"/></Border>
              <TextBlock Grid.Column="1" Style="{StaticResource Hint}" Margin="0,0,18,0" VerticalAlignment="Center" Text="Abre as configurações gráficas dentro do jogo. Aperte de novo para fechar."/>
              <Border Grid.Column="2" Background="#241A20" BorderBrush="#E10600" BorderThickness="1" CornerRadius="5" Padding="9,3" VerticalAlignment="Center" Margin="0,0,12,0"><TextBlock Text="F9" FontSize="13" FontWeight="Bold" Foreground="#FF4D4D"/></Border>
              <TextBlock Grid.Column="3" Style="{StaticResource Hint}" Margin="0" VerticalAlignment="Center" Text="Mostra o FPS. Aperte de novo para ver o painel completo e mais uma vez para desligar."/>
            </Grid>
          </Border>

          <!-- esquema de controles: icones dentro do jogo (mesmo mapeamento do VODKA: LARP_PROMPTS keys/playstation/xbox) -->
          <Border Style="{StaticResource Panel}">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="ESQUEMA DE CONTROLES"/>
              <TextBlock Style="{StaticResource Hint}" Margin="0,0,0,10" Text="Troca os ícones que aparecem dentro do jogo (HUD, menus e avisos), igual ao VODKA. Vale na próxima vez que jogar. DualSense: feche Steam Input e DS4Windows para o controle não ser sequestrado."/>
              <UniformGrid Columns="3">
                <RadioButton x:Name="CtrlPc" GroupName="ctrlscheme" Style="{StaticResource CardOption}" IsChecked="True">
                  <StackPanel>
                    <TextBlock Style="{StaticResource Title}" Text="PC"/>
                    <TextBlock Style="{StaticResource Hint}" Text="Padrão. Teclas do teclado e mouse (WASD, Espaço, Shift...)."/>
                  </StackPanel>
                </RadioButton>
                <RadioButton x:Name="CtrlPlayStation" GroupName="ctrlscheme" Style="{StaticResource CardOption}">
                  <StackPanel>
                    <TextBlock Style="{StaticResource Title}" Text="PlayStation"/>
                    <TextBlock Style="{StaticResource Hint}" Text="Botões do DualSense/DualShock (&#x25B3; &#x25CB; &#x2715; &#x25A1;, L1/R1, L2/R2)."/>
                  </StackPanel>
                </RadioButton>
                <RadioButton x:Name="CtrlXbox" GroupName="ctrlscheme" Style="{StaticResource CardOption}">
                  <StackPanel>
                    <TextBlock Style="{StaticResource Title}" Text="Xbox"/>
                    <TextBlock Style="{StaticResource Hint}" Text="Botões do controle Xbox (A B X Y, LB/RB, LT/RT)."/>
                  </StackPanel>
                </RadioButton>
              </UniformGrid>
            </StackPanel>
          </Border>

          <!-- v1.1 beta: presets graficos nomeados, so chaves confirmadas -->
          <Border Style="{StaticResource Panel}">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="PRESET GRÁFICO (v1.1 beta)"/>
              <TextBlock x:Name="GfxPresetHint" Style="{StaticResource Hint}" Margin="0,0,0,10" Text="Um clique ajusta console, resolução, upscaler, nitidez, texturas, limite de FPS e multiplicador num conjunto coerente. Depois dá para refinar no F10 e em Gráficos Avançados."/>
              <UniformGrid Columns="4">
                <Button x:Name="GfxFraco" Style="{StaticResource Btn}" Margin="0,0,8,0" Padding="10,10"><StackPanel><TextBlock Text="Fraco" FontWeight="Bold" FontSize="14" HorizontalAlignment="Center"/><TextBlock Text="GTX/RTX 20 · 6-8 GB" FontSize="11" Foreground="#A3A3B5" HorizontalAlignment="Center"/></StackPanel></Button>
                <Button x:Name="GfxEquilibrado" Style="{StaticResource Btn}" Margin="0,0,8,0" Padding="10,10"><StackPanel><TextBlock Text="Equilibrado" FontWeight="Bold" FontSize="14" HorizontalAlignment="Center"/><TextBlock Text="RTX 3060/4060 · 8 GB" FontSize="11" Foreground="#A3A3B5" HorizontalAlignment="Center"/></StackPanel></Button>
                <Button x:Name="GfxForte" Style="{StaticResource Btn}" Margin="0,0,8,0" Padding="10,10"><StackPanel><TextBlock Text="Forte" FontWeight="Bold" FontSize="14" HorizontalAlignment="Center"/><TextBlock Text="RTX 4070+ · 12 GB+" FontSize="11" Foreground="#A3A3B5" HorizontalAlignment="Center"/></StackPanel></Button>
                <Button x:Name="GfxUltra" Style="{StaticResource Btn}" Padding="10,10"><StackPanel><TextBlock Text="Ultra" FontWeight="Bold" FontSize="14" HorizontalAlignment="Center"/><TextBlock Text="RTX 50 · 16 GB" FontSize="11" Foreground="#A3A3B5" HorizontalAlignment="Center"/></StackPanel></Button>
              </UniformGrid>
              <Button x:Name="BtnPrepareShaders" Style="{StaticResource Btn}" Margin="0,10,0,0" Padding="12,8" HorizontalAlignment="Left"><TextBlock Text="Preparar shaders agora (recomendado na 1ª abertura da beta)" FontWeight="SemiBold" Foreground="#FF4D4D"/></Button>
            </StackPanel>
          </Border>

          <!-- geracao de quadros -->
          <Border Style="{StaticResource Panel}">
            <StackPanel>
              <Grid Margin="0,-4,10,8">
                <TextBlock Style="{StaticResource Section}" Margin="0" VerticalAlignment="Center" Text="GERAÇÃO DE QUADROS"/>
                <TextBlock HorizontalAlignment="Right" VerticalAlignment="Center" Margin="0,0,156,0" FontSize="12" Foreground="{StaticResource Muted}"><Run Text="Recomendado: "/><Run Text="ligada" Foreground="#FF4D4D" FontWeight="SemiBold"/></TextBlock>
                <Border HorizontalAlignment="Right" Background="#1E1418" BorderBrush="{StaticResource Line}" BorderThickness="1" CornerRadius="7" Padding="2">
                  <StackPanel Orientation="Horizontal">
                    <RadioButton x:Name="FgOn" GroupName="fg" Style="{StaticResource Switch}" IsChecked="True"><TextBlock Text="Ligada" FontSize="12" FontWeight="SemiBold"/></RadioButton>
                    <RadioButton x:Name="FgOff" GroupName="fg" Style="{StaticResource Switch}"><TextBlock Text="Desligada" FontSize="12" FontWeight="SemiBold"/></RadioButton>
                  </StackPanel>
                </Border>
              </Grid>
              <StackPanel x:Name="GenBox">
              <RadioButton x:Name="ModeDlss" GroupName="mode" Style="{StaticResource CardOption}">
                <Grid>
                  <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
                  <StackPanel>
                    <TextBlock Style="{StaticResource Title}" FontSize="17"><Run Text="MFG Super Motion"/><Run Text="  ·  DLSS Frame Generation" Foreground="#FF4D4D" FontSize="13"/></TextBlock>
                    <TextBlock Style="{StaticResource Hint}" Text="O DLSS Frame Generation da NVIDIA liberado nas RTX 2000 e 3000. Usa o movimento e a profundidade reais do jogo: a sensação de fluidez mais forte do Kauê Modz, até 6x."/>
                  </StackPanel>
                  <Border x:Name="DlssBadge" Grid.Column="1" Style="{StaticResource Badge}" VerticalAlignment="Top" Margin="12,2,0,0" Padding="9,3"><TextBlock Text="RECOMENDADO" FontSize="10.5" FontWeight="Bold" Foreground="#0B0B0F"/></Border>
                </Grid>
              </RadioButton>

              <Border x:Name="PresetBox" Background="#120D10" BorderBrush="#2E1414" BorderThickness="1" CornerRadius="12" Padding="14,4,4,4" Margin="16,0,10,12">
                <StackPanel>
                  <TextBlock Style="{StaticResource Section}" Margin="0,8,0,8" Text="ESTILO DO MFG SUPER MOTION"/>
                  <UniformGrid Columns="2">
                    <RadioButton x:Name="PresetC" GroupName="preset" Style="{StaticResource CardOption}">
                      <StackPanel>
                        <TextBlock Style="{StaticResource Title}" Text="Fluidez Máxima"/>
                        <TextBlock Style="{StaticResource Hint}" Text="O movimento mais liso possível. A imagem fica um pouco mais suave nas bordas e em fios finos."/>
                      </StackPanel>
                    </RadioButton>
                    <RadioButton x:Name="PresetA" GroupName="preset" Style="{StaticResource CardOption}">
                      <StackPanel>
                        <WrapPanel><TextBlock Style="{StaticResource Title}" Text="Fluidez alta, imagem mais limpa" Margin="0,0,8,0"/><Border Style="{StaticResource Badge}" Margin="0,2,0,0"><TextBlock Text="RECOMENDADO" FontSize="9.5" FontWeight="Bold" Foreground="#0B0B0F"/></Border></WrapPanel>
                        <TextBlock Style="{StaticResource Hint}" Text="Modelo completo: fios, bordas e o personagem mais definidos, com movimento um pouco menos suave."/>
                      </StackPanel>
                    </RadioButton>
                  </UniformGrid>
                </StackPanel>
              </Border>

              <TextBlock x:Name="OtherGenTitle" Style="{StaticResource Section}" Text="OUTROS GERADORES"/>
              <UniformGrid x:Name="OtherGenGrid" Columns="2">
                <RadioButton x:Name="ModeNative" GroupName="mode" Style="{StaticResource CardOption}">
                  <StackPanel>
                    <WrapPanel><TextBlock Style="{StaticResource Title}" Text="DLSS FG nativo" Margin="0,0,8,0"/><Border x:Name="NativeBadge" Style="{StaticResource Badge}" Margin="0,2,0,0" Visibility="Collapsed"><TextBlock Text="RECOMENDADO" FontSize="9.5" FontWeight="Bold" Foreground="#0B0B0F"/></Border></WrapPanel>
                    <TextBlock x:Name="NativeHint" Style="{StaticResource Hint}" Text="Tem RTX 40 ou 50? Esta é a melhor opção possível: usa o Frame Generation nativo da sua placa, sem mods. RTX 50 até 6x, RTX 40 em 2x."/>
                  </StackPanel>
                </RadioButton>
                <RadioButton x:Name="ModeMvfg" GroupName="mode" Style="{StaticResource CardOption}" Visibility="Collapsed">
                  <StackPanel>
                    <WrapPanel><TextBlock Style="{StaticResource Title}" Text="MVFG" Margin="0,0,8,0"/><Border x:Name="MvfgBadge" Style="{StaticResource Badge}" Margin="0,2,0,0"><TextBlock Text="RECOMENDADO" FontSize="9.5" FontWeight="Bold" Foreground="#0B0B0F"/></Border></WrapPanel>
                    <TextBlock Style="{StaticResource Hint}" Text="O gerador de quadros do Larp, que não depende da marca da placa. Vai até 6x. Quanto menos, mais limpa a imagem."/>
                  </StackPanel>
                </RadioButton>
                <RadioButton x:Name="ModeXess" GroupName="mode" Style="{StaticResource CardOption}" Visibility="Collapsed">
                  <StackPanel>
                    <WrapPanel><TextBlock Style="{StaticResource Title}" Text="XeSS FG" Margin="0,0,8,0"/><Border x:Name="XessBadge" Style="{StaticResource Badge}" Margin="0,2,0,0"><TextBlock Text="RECOMENDADO" FontSize="9.5" FontWeight="Bold" Foreground="#0B0B0F"/></Border></WrapPanel>
                    <TextBlock Style="{StaticResource Hint}" Text="O gerador de quadros da Intel, que também funciona em placas AMD. Só 2x."/>
                  </StackPanel>
                </RadioButton>
                <RadioButton x:Name="ModeFsr" GroupName="mode" Style="{StaticResource CardOption}">
                  <StackPanel>
                    <WrapPanel><TextBlock Style="{StaticResource Title}" Text="FSR 3 FG" Margin="0,0,8,0"/><Border x:Name="FsrBadge" Style="{StaticResource Badge}" Margin="0,2,0,0" Visibility="Collapsed"><TextBlock Text="RECOMENDADO" FontSize="9.5" FontWeight="Bold" Foreground="#0B0B0F"/></Border></WrapPanel>
                    <TextBlock Style="{StaticResource Hint}" Text="O gerador de quadros da AMD (FSR). Imagem boa e leve, mas só 2x."/>
                  </StackPanel>
                </RadioButton>
              </UniformGrid>
              </StackPanel>
            </StackPanel>
          </Border>

          <!-- multiplicador e console -->
          <Grid>
            <Grid.ColumnDefinitions><ColumnDefinition Width="1.3*"/><ColumnDefinition Width="14"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
            <Border Grid.Column="0" Style="{StaticResource Panel}" Padding="18,16,10,14">
              <StackPanel>
                <TextBlock Style="{StaticResource Section}" Text="MULTIPLICADOR"/>
                <StackPanel x:Name="MultPanel" Orientation="Horizontal">
                  <RadioButton GroupName="mult" Style="{StaticResource Pill}" Tag="2x"><TextBlock Text="2x" FontWeight="SemiBold"/></RadioButton>
                  <RadioButton GroupName="mult" Style="{StaticResource Pill}" Tag="3x"><TextBlock Text="3x" FontWeight="SemiBold"/></RadioButton>
                  <RadioButton GroupName="mult" Style="{StaticResource Pill}" Tag="4x"><StackPanel Orientation="Horizontal"><TextBlock Text="4x" FontWeight="SemiBold" VerticalAlignment="Center"/><Border x:Name="Mult4Badge" Style="{StaticResource Badge}" Margin="8,0,0,0"><TextBlock Text="RECOMENDADO" FontSize="9.5" FontWeight="Bold" Foreground="#0B0B0F"/></Border></StackPanel></RadioButton>
                  <RadioButton GroupName="mult" Style="{StaticResource Pill}" Tag="5x"><TextBlock Text="5x" FontWeight="SemiBold"/></RadioButton>
                  <RadioButton GroupName="mult" Style="{StaticResource Pill}" Tag="6x"><TextBlock Text="6x" FontWeight="SemiBold"/></RadioButton>
                </StackPanel>
                <TextBlock x:Name="MultHint" Style="{StaticResource Hint}" Margin="0,10,8,0"/>
              </StackPanel>
            </Border>
            <Border Grid.Column="2" Style="{StaticResource Panel}" Padding="18,16,8,4">
              <StackPanel>
                <TextBlock Style="{StaticResource Section}" Text="CONSOLE"/>
                <UniformGrid Columns="2">
                  <RadioButton x:Name="ConS" GroupName="console" Style="{StaticResource CardOption}">
                    <StackPanel>
                      <TextBlock Style="{StaticResource Title}" Text="Series S"/>
                      <TextBlock Style="{StaticResource Hint}" Text="Mais leve. Recomendado."/>
                    </StackPanel>
                  </RadioButton>
                  <RadioButton x:Name="ConX" GroupName="console" Style="{StaticResource CardOption}">
                    <StackPanel>
                      <TextBlock Style="{StaticResource Title}" Text="Series X"/>
                      <TextBlock Style="{StaticResource Hint}" Text="Gráficos base mais altos, mais pesado."/>
                    </StackPanel>
                  </RadioButton>
                </UniformGrid>
              </StackPanel>
            </Border>
          </Grid>

          <!-- pasta do jogo -->
          <Border Style="{StaticResource Panel}" Padding="18,14,14,14">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <StackPanel VerticalAlignment="Center">
                <TextBlock Style="{StaticResource Section}" Margin="0,0,0,4" Text="PASTA DO JOGO"/>
                <TextBlock x:Name="GameDirText" FontSize="13" Foreground="#F2F2F5" TextTrimming="CharacterEllipsis"/>
              </StackPanel>
              <Button x:Name="BtnGameDir" Grid.Column="1" Style="{StaticResource Btn}" Content="Trocar pasta" VerticalAlignment="Center" FontSize="12.5"/>
            </Grid>
          </Border>

          <!-- ETAPA 70: saves (abrir a pasta e importar de outra instalacao) -->
          <Border Style="{StaticResource Panel}" Padding="18,14,14,14">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <StackPanel VerticalAlignment="Center" Margin="0,0,12,0">
                <TextBlock Style="{StaticResource Section}" Margin="0,0,0,4" Text="SAVES"/>
                <TextBlock x:Name="SaveText" FontSize="13" Foreground="#F2F2F5" TextWrapping="Wrap"/>
                <TextBlock Style="{StaticResource Hint}" FontSize="12" Text="Importar traz o save de outra pasta do Kauê Modz, StivenLarp, Larp ou VODKA. O save atual vira backup antes."/>
              </StackPanel>
              <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center">
                <Button x:Name="BtnSaveOpen" Style="{StaticResource Btn}" Content="Abrir pasta" FontSize="12.5" Margin="0,0,8,0"/>
                <Button x:Name="BtnSaveImport" Style="{StaticResource Btn}" FontSize="12.5"><TextBlock Text="Importar save" FontWeight="SemiBold" Foreground="#FF4D4D"/></Button>
              </StackPanel>
            </Grid>
          </Border>

          <Border Style="{StaticResource Panel}" Padding="18,14,14,14">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Margin="0,0,0,4" Text="PRESETS DE SAVE"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="12" Margin="0,0,0,10" Text="Escolha um preset (igual ao Americas Launcher) e clique em Instalar: ele baixa e instala no lugar certo do Kauê Modz. Seu save atual vira backup antes. Prefere manual? Use Abrir pasta acima."/>
              <Grid><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
                <ComboBox x:Name="SavePresetBox" Style="{StaticResource DarkCombo}" FontSize="13" VerticalAlignment="Center" Margin="0,0,8,0"/>
                <Button x:Name="BtnSavePreset" Grid.Column="1" Style="{StaticResource Btn}" FontSize="12.5"><TextBlock Text="Instalar preset" FontWeight="SemiBold" Foreground="#FF4D4D"/></Button>
              </Grid>
            </StackPanel>
          </Border>
          <Border Background="#120D0D" BorderBrush="#2E1414" BorderThickness="1" CornerRadius="12" Padding="14,10" Margin="0,0,0,6">
            <TextBlock Style="{StaticResource Hint}" Margin="0">
              <Run Text="Dicas:" Foreground="#FF4D4D" FontWeight="Bold"/>
              <Run Text=" o F10 dentro do jogo continua ajustando tudo na hora. Feche Discord e navegador para sobrar RAM. Se algo ficar estranho, use Restaurar padrão com o jogo fechado."/>
            </TextBlock>
          </Border>
        </StackPanel>
      </ScrollViewer>

      <!-- pagina Graficos Avancados (ETAPA 44): as opcoes graficas do F10, montadas pelo codigo a partir de bin\graficos-avancados.txt -->
      <Grid x:Name="PageGraphics" Grid.Row="0" Margin="34,14,22,0" Visibility="Collapsed">
        <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/></Grid.RowDefinitions>
        <StackPanel Grid.Row="0">
          <TextBlock Text="Gráficos Avançados" FontSize="30" FontWeight="Bold"/>
          <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,4,0,14" Text="As mesmas opções gráficas do F10, para ajustar antes de abrir o jogo. Cada mudança é salva na hora no settings.ini. Padrão do jogo: deixa o valor que o jogo usaria. Geração de quadros e multiplicador ficam na aba Jogar."/>
          <WrapPanel x:Name="GraphicsTabs" Margin="0,0,0,8"/>
        </StackPanel>
        <ScrollViewer x:Name="GraphicsScroll" Grid.Row="1" VerticalScrollBarVisibility="Auto" Padding="0,0,6,10"><ScrollViewer.Resources><Style TargetType="ScrollBar" BasedOn="{StaticResource PinkBar}"/></ScrollViewer.Resources>
          <StackPanel x:Name="GraphicsList"/>
        </ScrollViewer>
      </Grid>

      <!-- pagina Mods v1.1: igual aos prints do VODKA, visual Kauê Modz -->
      <ScrollViewer x:Name="PageMods" Grid.Row="0" VerticalScrollBarVisibility="Auto" Padding="40,0,24,24" Visibility="Collapsed">
        <ScrollViewer.Resources><Style TargetType="ScrollBar" BasedOn="{StaticResource PinkBar}"/></ScrollViewer.Resources>
        <StackPanel MaxWidth="860" HorizontalAlignment="Left">
          <TextBlock Text="Mods" FontSize="34" FontWeight="Bold" Margin="0,6,0,6"/>
          <TextBlock Style="{StaticResource Hint}" FontSize="14" Margin="0,0,0,26" Text="As alterações valem na próxima vez que você jogar."/>
          <Grid Margin="0,0,0,28">
            <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
            <TextBlock Style="{StaticResource Hint}" FontSize="13.5" VerticalAlignment="Center" Margin="0,0,16,0" Text="Só adicione mods em que você confia. Copie os arquivos .dll ou .asi direto para a pasta de mods."/>
            <Button x:Name="BtnModsRefresh" Grid.Column="1" Style="{StaticResource Btn}" Content="&#x21BB;  Atualizar" FontSize="13.5" VerticalAlignment="Center"/>
          </Grid>
          <Grid Margin="0,0,0,18">
            <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
            <TextBlock Text="Mods nativos" FontSize="16" FontWeight="SemiBold" VerticalAlignment="Center"/>
            <CheckBox x:Name="ChkNativeMods" Grid.Column="1" Style="{StaticResource Toggle}"/>
          </Grid>
          <Border Background="#181212" BorderBrush="#2A2A36" BorderThickness="1" CornerRadius="14" Padding="20,16" Margin="0,0,0,8">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <StackPanel VerticalAlignment="Center" Margin="0,0,16,0">
                <TextBlock Text="Pasta de mods" FontSize="15" FontWeight="SemiBold"/>
                <TextBlock x:Name="ModsDirText" Style="{StaticResource Hint}" FontSize="12.5" TextWrapping="Wrap"/>
              </StackPanel>
              <Button x:Name="BtnModsOpen" Grid.Column="1" Style="{StaticResource Btn}" Content="&#x1F4C1;  Abrir pasta" FontSize="13.5" VerticalAlignment="Center"/>
            </Grid>
          </Border>
          <StackPanel x:Name="ModsList"/>
          <TextBlock x:Name="ModsEmpty" Style="{StaticResource Hint}" FontSize="13.5" Margin="0,14,0,0" Text="Nenhum mod encontrado. Copie um .dll ou .asi para a pasta de mods e clique em Atualizar."/>
          <Border Background="#1A0E0E" BorderBrush="#5A1A1A" BorderThickness="1" CornerRadius="14" Padding="20,16" Margin="0,22,0,0">
            <Grid><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <StackPanel VerticalAlignment="Center" Margin="0,0,16,0">
                <TextBlock Text="Kauê Modz Menu" FontSize="16" FontWeight="SemiBold"/>
                <TextBlock x:Name="MenuInstallText" Style="{StaticResource Hint}" FontSize="12.5" TextWrapping="Wrap" Text="Menu de mods do Kauê Modz. Um clique baixa e instala certinho dentro da pasta de mods (AppData)."/>
              </StackPanel>
              <Button x:Name="BtnInstallMenu" Grid.Column="1" Style="{StaticResource Btn}" FontSize="13.5" VerticalAlignment="Center"><TextBlock Text="Instalar Kauê Modz Menu" FontWeight="SemiBold" Foreground="#FF4D4D"/></Button>
            </Grid>
          </Border>
          <Grid Margin="0,34,0,0">
            <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
            <StackPanel VerticalAlignment="Center" Margin="0,0,16,0">
              <TextBlock Text="Pasta extra de mods" FontSize="16" FontWeight="SemiBold"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Text="Opcional. Os mods daqui carregam primeiro."/>
              <TextBlock x:Name="ExtraModsDirText" Style="{StaticResource Hint}" FontSize="12.5" TextWrapping="Wrap"/>
            </StackPanel>
            <Button x:Name="BtnExtraModsBrowse" Grid.Column="1" Style="{StaticResource Btn}" Content="Procurar..." FontSize="13.5" VerticalAlignment="Center"/>
          </Grid>
          <StackPanel x:Name="ExtraModsList" Margin="0,8,0,0"/>
          <Grid Margin="0,40,0,0">
            <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
            <TextBlock Style="{StaticResource Hint}" FontSize="13" VerticalAlignment="Center" Margin="0,0,16,0" Text="Veja o console para os mods que falharam ao carregar."/>
            <Button x:Name="BtnModsConsole" Grid.Column="1" Style="{StaticResource Btn}" Content="Console" FontSize="13.5" VerticalAlignment="Center"/>
          </Grid>
        </StackPanel>
      </ScrollViewer>
      <!-- pagina Sobre -->
      <ScrollViewer x:Name="PageGuide" Grid.Row="0" VerticalScrollBarVisibility="Auto" Padding="34,0,12,10" Visibility="Collapsed">
        <ScrollViewer.Resources><Style TargetType="ScrollBar" BasedOn="{StaticResource PinkBar}"/></ScrollViewer.Resources>
        <StackPanel>
          <TextBlock Text="Orientações" FontSize="30" FontWeight="Bold" Margin="0,0,0,6"/>
          <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,18" Text="Tudo o que ajuda o jogo a rodar liso e sem travadas na nossa build."/>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="1. ARQUIVO DE PAGINAÇÃO NO DISCO LOCAL C: (O MAIS IMPORTANTE)"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="O jogo usa muita memória. Quando a RAM enche, o Windows usa o arquivo de paginação no lugar dela. Se ele estiver num HD comum ou em outro disco, o jogo congela e engasga."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Altamente recomendado: deixe o arquivo de paginação só no Disco Local C:, de preferência num SSD NVMe, o mesmo do jogo. Deixe uns 40 GB livres no C:."/>
              <TextBlock x:Name="GuidePagefile" Style="{StaticResource Hint}" FontSize="13.5" Foreground="#FF4D4D" Margin="0,2,0,10" TextWrapping="Wrap"/>
              <TextBlock Style="{StaticResource Section}" Margin="0,4,0,8" Text="COMO TROCAR"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="1.  Aperte Win + R, digite sysdm.cpl e aperte Enter."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="2.  Na aba Avançado, em Desempenho, clique em Configurações."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="3.  De novo na aba Avançado, em Memória virtual, clique em Alterar."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="4.  Desmarque &quot;Gerenciar automaticamente o tamanho do arquivo de paginação de todas as unidades&quot;."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="5.  Clique na unidade C:, marque &quot;Tamanho gerenciado pelo sistema&quot; e clique em Definir."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="6.  Clique em cada outra unidade (D:, E:...), marque &quot;Sem arquivo de paginação&quot; e clique em Definir."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="7.  Clique em OK em todas as janelas e reinicie o PC."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="2. JOGO E STIVENLVDK NUM SSD"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Deixe a pasta do jogo e a pasta do Kauê Modz num SSD, de preferência NVMe. Num HD comum, o jogo demora muito para carregar e engasga ao andar pela cidade."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="3. PRIMEIRA ABERTURA: ESPERE OS SHADERS"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Na primeira vez, e depois de cada atualização, aparece &quot;Compilando pipelines&quot; no topo da tela. Deixe terminar: pode levar vários minutos. Nesse tempo o jogo fica mais lento e com engasgos, e isso é normal."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Depois disso, o jogo abre em poucos segundos. Não apague a pasta cache: é nela que ficam os shaders prontos."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="4. CACHE DE SHADERS DA NVIDIA"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="No Painel de Controle da NVIDIA, em Gerenciar as configurações em 3D, mude &quot;Tamanho do cache do sombreador&quot; para 10 GB ou Ilimitado. Com o padrão, o cache enche e o jogo volta a compilar."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="5. AGENDAMENTO DE GPU ACELERADO POR HARDWARE"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Ligue em Configurações do Windows &gt; Sistema &gt; Tela &gt; Gráficos &gt; Alterar configurações gráficas padrão. Reinicie o PC depois. O Frame Generation precisa dele ligado."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="6. DRIVER DE VÍDEO E PROGRAMAS ABERTOS"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Mantenha o driver da NVIDIA atualizado."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Com 16 GB de RAM, feche navegador, Discord com vídeo e outros programas pesados antes de jogar: sobra mais memória para o jogo."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="7. DENTRO DO JOGO"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="F10 abre as configurações. Q/E (LB/RB no controle) trocam de aba, as setas mudam a opção na hora e M troca para o menu clássico."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="F9 mostra o FPS. No segundo toque aparece o painel completo, e no terceiro o contador é desligado."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Prefira o modo de exibição sem borda. Trocar o modo de exibição com a geração de quadros ligada pode congelar a tela por alguns segundos."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Para mexer no settings.ini à mão, feche o jogo antes."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="8. CONTROLE"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Ligue o controle antes de abrir o jogo. Com ele ligado, o jogo mostra os botões do controle e esconde o cursor do mouse."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,16">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <StackPanel VerticalAlignment="Center" Margin="0,0,12,0">
                <TextBlock Style="{StaticResource Section}" Margin="0,0,0,6" Text="DÚVIDAS E AJUDA"/>
                <TextBlock Style="{StaticResource Hint}" FontSize="13.5"><Run Text="Precisa de ajuda ou tem alguma dúvida? Siga-nos no X: "/><Run Text="@eukaueyago" Foreground="#FF4D4D" FontWeight="Bold"/></TextBlock>
              </StackPanel>
              <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center">
                <Button x:Name="BtnServerGuide" Style="{StaticResource Btn}" Content="Siga-nos no X" FontSize="12.5" Margin="0,0,8,0"/>
                <Button x:Name="BtnDiscordGuide" Style="{StaticResource Btn}" Content="YouTube @eukaueyago" FontSize="12.5"/>
              </StackPanel>
            </Grid>
          </Border>
        </StackPanel>
      </ScrollViewer>
      <ScrollViewer x:Name="PageFixes" Grid.Row="0" VerticalScrollBarVisibility="Auto" Padding="34,0,12,10" Visibility="Collapsed">
        <ScrollViewer.Resources><Style TargetType="ScrollBar" BasedOn="{StaticResource PinkBar}"/></ScrollViewer.Resources>
        <StackPanel>
          <TextBlock Text="Correções realizadas" FontSize="30" FontWeight="Bold" Margin="0,0,0,6"/>
          <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,18" Text="Tudo o que foi corrigido e melhorado no Kauê Modz até agora, incluindo erros do VODKA e do Larp que a nossa build resolveu."/>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,10"><StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="PORT VODKA 0.6.3 → 0.7.3 (TUDO QUE VEIO DO PORT)"/>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="VODKA 0.6.3: menu inicial responde enquanto pipelines compilam; alinhamento de renderização restaurado atrás dos reflexos listrados; hotfix de entrada do menu e reflexos."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="VODKA 0.7.0: saves em segundo plano; FOV de primeira pessoa 70°–120° no F10; página de Mods/VISE; suporte experimental Radeon RDNA 2+."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="VODKA 0.7.0: colunas granuladas e blocos quadrados nas sombras ray-traced corrigidos; reflexos Ultra GI listrados corrigidos; overlay F9 redimensionável."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="VODKA 0.7.1: partículas corrigidas — fumaça não pisca nem troca de textura (emissores casados às próprias texturas em GPUs de 32 lanes)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="VODKA 0.7.1: streaming de texturas mais estável (textura completa anterior mantida se faltar VRAM), reflexos na água corrigidos e menos travadas de streaming."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="VODKA 0.7.1: preparação de shaders mais estável — até 8 configurações no cache, retomada quando a RAM volta, progresso visível e shaders mantidos mesmo se o cache em disco falhar."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="VODKA 0.7.1: controles mais confiáveis — retorno após fechar o F10 mesmo com drift, botões do mouse liberados ao perder foco e prompts seguindo seu binding."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="VODKA 0.7.1: Radeon — vidro do carro pulado na RX 6000 (evita hang de driver), padrões RDNA 3 na RX 7600M XT e matemática mais conservadora nas RX 9000."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="VODKA 0.7.1: diagnósticos melhores — DLL/função faltante nomeada, parada antes do gameplay se o D3D12 falhar e leitura de save inconsistente rejeitada."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="VODKA 0.7.1: limite de 40 FPS explícito preservado, histórico do FSR resetado após upscale perdido e Frame Warp opt-in (desligado por padrão)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="VODKA 0.7.2: shaders ligando recursos direto (mais FPS), streaming devolvendo memória antes quando a VRAM estoura e menos páginas guardadas em PC com 16 GB de RAM. Os arquivos novos de ligação (.cbvs/.srvs/.tsrvs/.tuavs) vêm completos no pacote — atualizar por cima sem eles era o erro documentado do updater antigo."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="VODKA 0.7.3: hotfix dos blocos escuros 16x16 nas RTX 40, sidecars faltantes restaurados, streaming e ritmo de CPU melhores. Na primeira abertura desta beta os shaders recompilam uma vez (formato novo); mantenha a pasta cache."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Kauê Modz v1.1 beta: preset de save agora SUBSTITUI o save (antes copiava por cima e o jogo continuava no save antigo), com backup renomeado, verificação por hash e restauração se falhar. Presets gráficos Fraco/Equilibrado/Forte/Ultra, catálogo de Gráficos Avançados com os nomes atuais das chaves e atualização preservando settings/options/cache AMD."/></Grid>
            </StackPanel></Border>

          <Border Style="{StaticResource Panel}" Padding="18,16,18,10">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="DESEMPENHO E ESTABILIDADE"/>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Menos engasgos durante o jogo."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Correção oficial da NVIDIA para os blocos que apareciam nas sombras do sol."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Menos uso de memória RAM: acabou com os congelamentos em PCs com 16 GB."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Shaders compilados em 4 threads: a primeira abertura fica mais rápida."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Núcleo trocado para o VODKA, mais rápido e estável, e atualizado para a versão 0.7.3 na v1.1 beta (com tudo do 0.6.3 pra frente)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Suporte experimental a placas AMD: o launcher detecta a placa e abre o núcleo do Larp nas AMD e o VODKA nas NVIDIA."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Núcleo para AMD trocado para o larp-amd 4.7.3, com todas as nossas melhorias mantidas."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Abertura em uns 10 segundos depois da primeira vez (VODKA 0.5.5)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Mais pipelines preparados no carregamento, para reduzir travadas em cutscenes e áreas movimentadas (VODKA 0.6.0). Quanto mais RAM livre, melhor."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Corrigidas a franja colorida na beira da água e geometrias inválidas no ray tracing (VODKA 0.6.0)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Corrigidos os blocos brancos e rosa na fumaça das boates (VODKA 0.6.1)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Menos travadas ao mirar, dar zoom e em tiroteios (VODKA 0.6.1 e 0.6.2)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="O menu inicial responde enquanto os pipelines compilam (VODKA 0.6.3)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="VODKA 0.7.0: saves em segundo plano, FOV de primeira pessoa ajustável no F10, página de Mods com VISE, sombras/reflexos corrigidos e menos memória compilando shaders."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="VODKA 0.7.1: partículas corrigidas (fumaça não pisca mais), preparação de shaders mais estável, streaming de texturas e controles mais confiáveis. Na primeira abertura os shaders recompilam uma vez; mantenha o cache."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Corrigida a fumaça e as explosões vermelhas/laranja à noite e em lugares fechados."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Corrigido o chuviscado que aparecia no DLSS Ray Reconstruction."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Novas resoluções 16:10 (1920x1200, 2560x1600 e outras)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Resolução até 4K fácil de escolher no launcher e também no F10, em NVIDIA e AMD."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="DLSS padrão em Balanceado: melhor equilíbrio entre imagem e FPS."/></Grid>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,10">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="GERAÇÃO DE QUADROS"/>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="MFG Super Motion: o DLSS Frame Generation liberado nas RTX 2000 e 3000."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Geração de quadros liberada até 6x (o VODKA oficial vai até 4x)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Estilo &quot;Fluidez alta, imagem mais limpa&quot; (modelo completo) como padrão recomendado."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="DLSS FG nativo para RTX 40 e 50, sem mods. Nas RTX 50, já vem marcado e vai até 6x."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="XeSS FG, o gerador da Intel, nas placas AMD (2x). O MVFG continua, até 6x."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Chave para desligar a geração de quadros direto no launcher, em NVIDIA e AMD."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="O 6x não cai mais para 4x quando o Frame Generation é religado (depois de um Alt+Tab, por exemplo)."/></Grid>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,10">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="MENU F10 E PAINEL F9"/>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="F10, painel F9 e aviso de compilação traduzidos para português, com 25 opções que faltavam."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="F10 com visual novo (o do Larp): abas no topo e a explicação de cada opção ao lado. A tecla M volta para o menu clássico."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Corrigido o travamento ao mexer nas opções do F10 com as setas."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Setas mudam a opção na hora; LB/RB (ou Q/E) trocam de aba."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Corrigido o jogo sem controle depois de fechar o F10 (precisava clicar para voltar a jogar)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="O rodapé do F10 mostra os botões do controle quando ele está ligado."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Painel F9 com o FPS da geração de quadros em destaque e o FPS base do jogo ao lado."/></Grid>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,10">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="CONTROLE E MOUSE"/>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Um analógico com drift leve não trava mais o controle nem troca os ícones da tela para o teclado."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Com o controle ligado, os ícones do jogo ficam sempre os do controle."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Cursor do Windows escondido no jogo, no mapa e nos menus quando o controle está em uso."/></Grid>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,10">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="LAUNCHER"/>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Launcher próprio do Kauê Modz, em preto e vermelho, com a escolha da pasta do jogo."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Gráficos Avançados: mais de 100 opções gráficas em abas por categoria, para ajustar fora do jogo."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Atualização automática: quando sai uma versão nova, clique no aviso e o launcher baixa e instala sozinho."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Importar save acha sozinho os saves do Larp, do LarpCity e do VODKA, e faz backup do atual antes."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Corrigida a confirmação do Importar save, que dizia 0 jogos salvos mesmo quando havia save."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Aviso do Agendamento de GPU acelerado por hardware, sem o falso &quot;desligado&quot;."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="&quot;Restaurar padrão&quot; volta tudo ao padrão do Kauê Modz, inclusive o menu F10 novo."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Título da janela do jogo com o nome Kauê Modz."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#E10600" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="AMD (experimental): F9, F10 e aviso de compilação com o mesmo visual preto e vermelho da versão NVIDIA."/></Grid>
            </StackPanel>
          </Border>
        </StackPanel>
      </ScrollViewer>
      <ScrollViewer x:Name="PageAbout" Grid.Row="0" VerticalScrollBarVisibility="Hidden" Padding="34,0,30,10" Visibility="Collapsed">
        <StackPanel>
          <TextBlock Text="Sobre e créditos" FontSize="30" FontWeight="Bold" Margin="0,0,0,20"/>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,16">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="O QUE É O STIVENLVDK"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Text="O Kauê Modz é uma build feita com as melhores features do Larp e do VODKA: tudo de melhor unido em uma coisa só, e otimizado."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,8,0,0" Text="Tudo traduzido para português, com a geração de quadros (MFG Super Motion) liberada em até 6x para as placas de vídeo RTX das séries 2000 e 3000."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,16">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="QUEM FEZ"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5"><Run Text="Build feita por "/><Run Text="Kauê Modz" Foreground="#FF4D4D" FontWeight="Bold"/><Run Text=": "/><Hyperlink NavigateUri="https://www.youtube.com/@eukaueyago" Foreground="#FF4D4D">youtube.com/@eukaueyago</Hyperlink><Run Text=" · X: "/><Hyperlink NavigateUri="https://x.com/eukaueyago" Foreground="#FF4D4D">x.com/eukaueyago</Hyperlink></TextBlock>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,16">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <StackPanel VerticalAlignment="Center" Margin="0,0,12,0">
                <TextBlock Style="{StaticResource Section}" Margin="0,0,0,6" Text="DÚVIDAS E AJUDA"/>
                <TextBlock Style="{StaticResource Hint}" FontSize="13.5"><Run Text="Precisa de ajuda ou tem alguma dúvida? Siga-nos no X: "/><Run Text="@eukaueyago" Foreground="#FF4D4D" FontWeight="Bold"/></TextBlock>
              </StackPanel>
              <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center">
                <Button x:Name="BtnServerAbout" Style="{StaticResource Btn}" Content="Siga-nos no X" FontSize="12.5" Margin="0,0,8,0"/>
                <Button x:Name="BtnDiscord" Style="{StaticResource Btn}" Content="YouTube @eukaueyago" FontSize="12.5"/>
              </StackPanel>
            </Grid>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,16">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="CRÉDITOS"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,8"><Run Text="StivenLVDK, por Stiven Melo, GPL-3.0 (a base desta build): "/><Hyperlink NavigateUri="https://github.com/Stiven0101/StivenLVDK" Foreground="#FF4D4D">github.com/Stiven0101/StivenLVDK</Hyperlink></TextBlock>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,8"><Run Text="Larp (LarpCity), o projeto original e base das features, GPL-3.0: "/><Hyperlink NavigateUri="https://github.com/larpcity/larp" Foreground="#FF4D4D">github.com/larpcity/larp</Hyperlink></TextBlock>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,8"><Run Text="larp-amd, por iceboerg00, GPL-3.0 (a base do núcleo para AMD): "/><Hyperlink NavigateUri="https://github.com/iceboerg00/larp-amd" Foreground="#FF4D4D">github.com/iceboerg00/larp-amd</Hyperlink></TextBlock>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,8"><Run Text="VODKA v0.7.3, por skuza, GPL-3.0 (o núcleo principal, com tudo do 0.6.3 pra frente; F10 em português): "/><Hyperlink NavigateUri="https://github.com/skuza-oss/vodka" Foreground="#FF4D4D">github.com/skuza-oss/vodka</Hyperlink></TextBlock>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,8" Text="MFG Super Motion (dlssg_sm86), por sdli1995, MIT."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,8"><Run Text="Layout da interface inspirado no AmericasLauncher, por isaac-btw, GPL-3.0: "/><Hyperlink NavigateUri="https://github.com/isaac-btw/AmericasLauncher" Foreground="#FF4D4D">github.com/isaac-btw/AmericasLauncher</Hyperlink></TextBlock>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Text="NVIDIA Streamline e DLSS. Intel XeSS Frame Generation."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,16">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <StackPanel VerticalAlignment="Center" Margin="0,0,12,0">
                <TextBlock Style="{StaticResource Section}" Margin="0,0,0,6" Text="APOIE MEU PROJETO"/>
                <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Text="Para apoiar o Kauê Modz, é só se inscrever no canal e ativar o sino: youtube.com/@eukaueyago"/>
              </StackPanel>
              <Button x:Name="BtnYoutubeAbout" Grid.Column="1" Style="{StaticResource Btn}" Content="Inscrever-se no canal" FontSize="12.5" VerticalAlignment="Center"/>
            </Grid>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,16">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="KAUÊ MODZ NO GITHUB"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13"><Hyperlink NavigateUri="https://github.com/kaueyago/Kaue-Modz" Foreground="#FF4D4D">github.com/kaueyago/Kaue-Modz</Hyperlink></TextBlock>
            </StackPanel>
          </Border>
        </StackPanel>
      </ScrollViewer>
    </Grid>

    <!-- barra de acao -->
    <Border Grid.Row="2" Grid.ColumnSpan="2" Background="#0E0E12" BorderBrush="{StaticResource Line}" BorderThickness="0,1,0,0" Padding="20,12,20,12">
      <Grid>
        <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
        <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
          <Ellipse Width="8" Height="8" Fill="#E10600" Margin="0,0,10,0" VerticalAlignment="Center"/>
          <TextBlock x:Name="Status" Style="{StaticResource Hint}" Margin="0" Text="Pronto para jogar." VerticalAlignment="Center" MaxWidth="460"/>
        </StackPanel>
        <Button x:Name="BtnRestore" Grid.Column="1" Style="{StaticResource Btn}" Content="Restaurar padrão" Margin="0,0,10,0"/>
        <Button x:Name="BtnFolder" Grid.Column="2" Style="{StaticResource Btn}" Content="Abrir pasta" Margin="0,0,14,0"/>
        <Button x:Name="BtnPlay" Grid.Column="3" Cursor="Hand">
          <Button.Template>
            <ControlTemplate TargetType="Button">
              <Border x:Name="b" CornerRadius="8" Padding="40,12" Background="#E10600">
                <StackPanel Orientation="Horizontal">
                  <TextBlock Text="&#x25B6;" FontSize="14" Foreground="#0B0B0F" VerticalAlignment="Center" Margin="0,0,10,0"/>
                  <TextBlock Text="JOGAR" FontSize="19" FontWeight="Black" Foreground="#0B0B0F"/>
                </StackPanel>
              </Border>
              <ControlTemplate.Triggers>
                <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Background" Value="#FF2A2A"/></Trigger>
                <Trigger Property="IsEnabled" Value="False"><Setter TargetName="b" Property="Opacity" Value="0.4"/></Trigger>
              </ControlTemplate.Triggers>
            </ControlTemplate>
          </Button.Template>
        </Button>
      </Grid>
    </Border>

    <!-- progresso da atualizacao automatica: nao trava a janela -->
    <Border x:Name="UpdateProgressPanel" Grid.RowSpan="3" Grid.ColumnSpan="2" Background="#CC0B0B0F" Visibility="Collapsed">
      <Border Background="#181212" BorderBrush="#E10600" BorderThickness="1" CornerRadius="16" Width="560" Padding="34,28" HorizontalAlignment="Center" VerticalAlignment="Center">
        <StackPanel>
          <TextBlock x:Name="UpdateProgressTitle" Text="Atualizando o Kauê Modz" FontSize="22" FontWeight="Black" Foreground="#F2F2F5"/>
          <TextBlock x:Name="UpdateProgressText" Text="Preparando..." FontSize="13" Foreground="#A3A3B5" Margin="0,8,0,16" TextWrapping="Wrap"/>
          <ProgressBar x:Name="UpdateProgress" Minimum="0" Maximum="100" Value="0" Height="14" Foreground="#E10600" Background="#2A2A36" BorderThickness="0"/>
          <TextBlock x:Name="UpdateProgressPct" Text="0%" FontSize="13" FontWeight="Bold" Foreground="#FF4D4D" HorizontalAlignment="Right" Margin="0,8,0,0"/>
          <TextBlock x:Name="UpdateProgressHint" Text="Pode deixar aberto: o launcher continua respondendo e reabre sozinho no final." FontSize="11.5" Foreground="#7C7C8E" Margin="0,6,0,0"/>
        </StackPanel>
      </Border>
    </Border>

    <!-- primeira vez: escolher a pasta do jogo -->
    <Border x:Name="Welcome" Grid.RowSpan="3" Grid.ColumnSpan="2" Background="#F20B0B0F" Visibility="Collapsed">
      <Border Background="#181212" BorderBrush="#E10600" BorderThickness="1" CornerRadius="14"
              Width="560" Padding="34,30" HorizontalAlignment="Center" VerticalAlignment="Center">
        <StackPanel>
          <Image x:Name="WelcomeLogo" Height="160" HorizontalAlignment="Center" Margin="0,-6,0,10" RenderOptions.BitmapScalingMode="HighQuality"/>
          <TextBlock FontSize="34" FontWeight="Black" HorizontalAlignment="Center">
            <Run Text="Bem-vindo ao " Foreground="#F2F2F5"/><Run Text="Kauê " Foreground="#F2F2F5"/><Run Text="Modz" Foreground="#E10600"/>
          </TextBlock>
          <TextBlock Style="{StaticResource Hint}" FontSize="14" TextAlignment="Center" Margin="0,14,0,0"
                     Text="Para começar, escolha a pasta raiz do jogo: a pasta que tem o arquivo game_scarlett_master.exe."/>
          <TextBlock Style="{StaticResource Hint}" TextAlignment="Center" Margin="0,8,0,0"
                     Text="Isso só é pedido uma vez. Depois é só escolher como jogar e clicar em JOGAR."/>
          <Button x:Name="BtnWelcome" Style="{StaticResource Btn}" Margin="0,24,0,0" HorizontalAlignment="Center" FontSize="15">
            <TextBlock Text="Escolher pasta do jogo" FontWeight="SemiBold" Foreground="#FF4D4D"/>
          </Button>
          <TextBlock x:Name="WelcomeStatus" Style="{StaticResource Hint}" TextAlignment="Center" Foreground="#FF6B6B" Margin="0,12,0,0"/>
          <Button x:Name="BtnWelcomeClose" Style="{StaticResource Btn}" Margin="0,18,0,0" HorizontalAlignment="Center" Content="Fechar"/>
        </StackPanel>
      </Border>
    </Border>
    <!-- primeira vez: orientacao do arquivo de paginacao (ETAPA 66) -->
    <Border x:Name="Guide" Grid.RowSpan="3" Grid.ColumnSpan="2" Background="#F20B0B0F" Visibility="Collapsed">
      <Border Background="#181212" BorderBrush="#E10600" BorderThickness="1" CornerRadius="14" Width="640" Padding="32,26" HorizontalAlignment="Center" VerticalAlignment="Center">
        <StackPanel>
          <TextBlock FontSize="26" FontWeight="Black" HorizontalAlignment="Center"><Run Text="Antes de jogar" Foreground="#F2F2F5"/></TextBlock>
          <TextBlock Style="{StaticResource Hint}" FontSize="14" TextAlignment="Center" Margin="0,10,0,14" TextWrapping="Wrap" Text="É altamente recomendado deixar o arquivo de paginação do Windows no Disco Local C:, de preferência num SSD NVMe, junto com o jogo. Sem isso o jogo pode congelar e engasgar quando a memória RAM enche."/>
          <TextBlock x:Name="GuidePagefilePop" Style="{StaticResource Hint}" FontSize="13.5" Foreground="#FF4D4D" TextAlignment="Center" Margin="0,0,0,14" TextWrapping="Wrap"/>
          <Border Background="#120D10" BorderBrush="#2E1414" BorderThickness="1" CornerRadius="12" Padding="16,12,16,8">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Margin="0,0,0,8" Text="COMO TROCAR"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="1.  Aperte Win + R, digite sysdm.cpl e aperte Enter."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="2.  Na aba Avançado, em Desempenho, clique em Configurações."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="3.  De novo na aba Avançado, em Memória virtual, clique em Alterar."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="4.  Desmarque &quot;Gerenciar automaticamente o tamanho do arquivo de paginação de todas as unidades&quot;."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="5.  Clique na unidade C:, marque &quot;Tamanho gerenciado pelo sistema&quot; e clique em Definir."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="6.  Clique em cada outra unidade (D:, E:...), marque &quot;Sem arquivo de paginação&quot; e clique em Definir."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="7.  Clique em OK em todas as janelas e reinicie o PC."/>
            </StackPanel>
          </Border>
          <StackPanel Orientation="Horizontal" HorizontalAlignment="Center" Margin="0,20,0,0">
            <Button x:Name="BtnGuideAll" Style="{StaticResource Btn}" Margin="0,0,10,0" Content="Ver todas as orientações"/>
            <Button x:Name="BtnGuideOk" Style="{StaticResource Btn}"><TextBlock Text="Entendi" FontWeight="SemiBold" Foreground="#FF4D4D"/></Button>
          </StackPanel>
          <TextBlock Style="{StaticResource Hint}" FontSize="12" TextAlignment="Center" Margin="0,12,0,0" Text="Esta janela só aparece uma vez. As orientações ficam na aba Orientações, no menu ao lado."/>
        </StackPanel>
      </Border>
    </Border>

  </Grid>
</Window>
'@

$win = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
$ui = @{}
'ModeDlss','ModeNative','NativeHint','ModeMvfg','ModeXess','ModeFsr','PresetBox','PresetC','PresetA','MultPanel','MultHint','ConS','ConX','FgOn','FgOff','GenBox',
'BtnRestore','BtnFolder','BtnPlay','CtrlPc','CtrlPlayStation','CtrlXbox','Status','UpdateBox','GameDirText','BtnGameDir','Welcome','BtnWelcome','WelcomeStatus' |
    ForEach-Object { $ui[$_] = $win.FindName($_) }
# ETAPA 40: janela sem a moldura do Windows (como o launcher do VODKA): arrastar, minimizar, fechar e as paginas.
$win.FindName('TitleBar').Add_MouseLeftButtonDown({ try { $win.DragMove() } catch {} })
$win.FindName('BtnMin').Add_Click({ $win.WindowState = 'Minimized' })
$win.FindName('BtnClose').Add_Click({ $win.Close() })
$win.FindName('BtnPlayHero').Add_Click({ $ui.BtnPlay.RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Primitives.ButtonBase]::ClickEvent)) })
$win.FindName('BtnMax').Add_Click({ if ($win.WindowState -eq 'Maximized') { $win.WindowState = 'Normal' } else { $win.WindowState = 'Maximized' } })
$win.FindName('BtnWelcomeClose').Add_Click({ $win.Close() })
$pages = @('PagePlay', 'PageGraphics', 'PageMods', 'PageFixes', 'PageAbout', 'PageGuide')
function Show-Page([string]$name) {
    foreach ($p in $pages) { $win.FindName($p).Visibility = $(if ($p -eq $name) { 'Visible' } else { 'Collapsed' }) }
}
$win.FindName('NavPlay').Add_Checked({ Show-Page 'PagePlay' })
$win.FindName('NavGraphics').Add_Checked({ Show-Page 'PageGraphics'; Update-GraphicsPage })
$win.FindName('NavMods').Add_Checked({ Show-Page 'PageMods'; Update-ModsPage })
$win.FindName('NavFixes').Add_Checked({ Show-Page 'PageFixes' })
$win.FindName('NavAbout').Add_Checked({ Show-Page 'PageAbout' })
$win.FindName('NavGuide').Add_Checked({ Show-Page 'PageGuide' })

# logo e icone (bin\assets). Sem os arquivos, o launcher abre igual, so sem a imagem.
function Read-Image([string]$path) {
    if (-not (Test-Path $path)) { return $null }
    $b = New-Object Windows.Media.Imaging.BitmapImage
    $b.BeginInit(); $b.CacheOption = 'OnLoad'; $b.UriSource = [Uri]$path; $b.EndInit(); $b.Freeze(); $b
}
$logoImg = Read-Image (Join-Path $bin 'assets\logo-sidebar.png'); if (-not $logoImg) { $logoImg = Read-Image (Join-Path $bin 'assets\logo.png') }
$heroImg = Read-Image (Join-Path $bin 'assets\hero.jpg'); if ($heroImg) { $win.FindName('HeroImg').Source = $heroImg }
if ($logoImg) { $win.FindName('LogoImg').Source = $logoImg; $win.FindName('WelcomeLogo').Source = $logoImg }
# contato: X e YouTube, nas abas Sobre e Orientacoes
foreach ($n in 'BtnDiscord', 'BtnDiscordGuide', 'BtnYoutubeAbout') {
    $win.FindName($n).Add_Click({ Start-Process $youtubeUrl })
}
# Siga-nos no X, no menu lateral e nas abas Sobre e Orientacoes
foreach ($n in 'BtnServer', 'BtnServerAbout', 'BtnServerGuide') { $win.FindName($n).Add_Click({ Start-Process $xUrl }) }
$win.AddHandler([Windows.Documents.Hyperlink]::RequestNavigateEvent, [Windows.Navigation.RequestNavigateEventHandler]{ param($s, $e) Start-Process $e.Uri.AbsoluteUri; $e.Handled = $true })
# icone na barra de tarefas: identidade propria (nao agrupar como PowerShell) + brasao KM
try {
    if (-not ('KaueModzShell' -as [type])) {
        Add-Type -TypeDefinition 'using System.Runtime.InteropServices; public static class KaueModzShell { [DllImport("shell32.dll")] public static extern int SetCurrentProcessExplicitAppUserModelID([MarshalAs(UnmanagedType.LPWStr)] string AppID); }'
    }
    [void][KaueModzShell]::SetCurrentProcessExplicitAppUserModelID('KaueModz.Launcher')
} catch {}
$iconFile = Join-Path $bin 'assets\icon.png'
if (-not (Test-Path $iconFile)) { $iconFile = Join-Path $bin 'assets\icon.ico' }
if (Test-Path $iconFile) { try { $win.Icon = [Windows.Media.Imaging.BitmapFrame]::Create([Uri]$iconFile) } catch {} }
try { $win.TaskbarItemInfo = New-Object Windows.Shell.TaskbarItemInfo } catch {}


# --- aba Mods v1.1 (igual aos prints do VODKA: toggles, pasta, pasta extra, console) ---
$appDataDir = Join-Path $env:LOCALAPPDATA 'KaueModz'
$modsDir = Join-Path $appDataDir 'mods'
# v1.1.1: mods moram no AppData (launcher em 1 so .exe); migra o que estava em bin\mods
try {
    New-Item -ItemType Directory -Force $modsDir | Out-Null
    $oldMods = Join-Path $bin 'mods'
    if ((Test-Path $oldMods) -and -not (Get-ChildItem $modsDir -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'LEIA-MODS.txt' })) {
        Get-ChildItem $oldMods -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'LEIA-MODS.txt' } | ForEach-Object { Copy-Item $_.FullName $modsDir -Recurse -Force -ErrorAction SilentlyContinue }
    }
} catch {}
function Get-ModFiles([string]$dir) {
    if (-not $dir -or -not (Test-Path $dir)) { return @() }
    $files = @()
    foreach ($f in Get-ChildItem $dir -File -ErrorAction SilentlyContinue) {
        if ($f.Name -match '\.(dll|asi)$') { $files += [pscustomobject]@{ Name = $f.Name; Path = $f.FullName; Enabled = $true } }
        elseif ($f.Name -match '\.(dll|asi)\.(disabled|off)$') { $files += [pscustomobject]@{ Name = ($f.Name -replace '\.(disabled|off)$', ''); Path = $f.FullName; Enabled = $false } }
    }
    @($files | Sort-Object Name)
}
function Add-ModRows($list, $mods, [bool]$hasViceHook) {
    foreach ($m in $mods) {
        $border = New-Object Windows.Controls.Border
        $border.BorderBrush = [Windows.Media.BrushConverter]::new().ConvertFromString('#2A2A36')
        $border.BorderThickness = '0,0,0,1'; $border.Padding = '4,14,4,14'
        $row = New-Object Windows.Controls.Grid
        $c1 = New-Object Windows.Controls.ColumnDefinition; $c1.Width = '*'
        $c2 = New-Object Windows.Controls.ColumnDefinition; $c2.Width = 'Auto'
        $row.ColumnDefinitions.Add($c1); $row.ColumnDefinitions.Add($c2)
        $stack = New-Object Windows.Controls.StackPanel; $stack.VerticalAlignment = 'Center'
        $label = New-Object Windows.Controls.TextBlock
        $label.Text = $m.Name; $label.FontSize = 15; $label.FontWeight = 'SemiBold'
        $label.Foreground = [Windows.Media.BrushConverter]::new().ConvertFromString('#F2F2F5')
        $stack.Children.Add($label) | Out-Null
        if ($m.Enabled -and $hasViceHook -and $m.Name -match '\.asi$') {
            $sub = New-Object Windows.Controls.TextBlock
            $sub.Text = 'ViceHook'; $sub.FontSize = 12.5; $sub.Margin = '0,2,0,0'
            $sub.Foreground = [Windows.Media.BrushConverter]::new().ConvertFromString('#A3A3B5')
            $stack.Children.Add($sub) | Out-Null
        }
        [Windows.Controls.Grid]::SetColumn($stack, 0); $row.Children.Add($stack) | Out-Null
        $box = New-Object Windows.Controls.CheckBox
        $box.Style = $win.FindResource('Toggle')
        $box.IsChecked = $m.Enabled; $box.Tag = $m.Path; $box.VerticalAlignment = 'Center'
        $box.Add_Click({
            $path = [string]$this.Tag
            try {
                if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de mexer nos mods.'; Update-ModsPage; return }
                $target = if ($this.IsChecked) { $path -replace '\.(disabled|off)$', '' } else { "$path.disabled" }
                if (Test-Path $target) { throw "ja existe $target" }
                Move-Item -LiteralPath $path -Destination $target
                $ui.Status.Text = "Mod $(Split-Path $target -Leaf) $(if ($this.IsChecked) { 'ativado' } else { 'desativado' }). Vale na próxima vez que jogar."
            } catch { $ui.Status.Text = "Erro no mod: $($_.Exception.Message)" }
            Update-ModsPage
        })
        [Windows.Controls.Grid]::SetColumn($box, 1); $row.Children.Add($box) | Out-Null
        $border.Child = $row; $list.Children.Add($border) | Out-Null
    }
}
function Update-ModsPage {
    if (-not (Test-Path $modsDir)) { New-Item -ItemType Directory -Force $modsDir | Out-Null }
    $win.FindName('ModsDirText').Text = $modsDir
    if ((Test-Path (Join-Path $modsDir 'KaueModz.asi')) -or (Test-Path (Join-Path $modsDir 'KaueModz.asi.disabled'))) { $win.FindName('MenuInstallText').Text = 'Kauê Modz Menu já instalado na pasta de mods. Clique para atualizar/reinstalar.' }
    $win.FindName('ChkNativeMods').IsChecked = ($state.nativeMods -ne 'off')
    $mods = Get-ModFiles $modsDir
    $list = $win.FindName('ModsList'); $list.Children.Clear()
    $win.FindName('ModsEmpty').Visibility = $(if ($mods.Count) { 'Collapsed' } else { 'Visible' })
    Add-ModRows $list $mods ([bool]($mods | Where-Object { $_.Enabled -and $_.Name -ieq 'ViceHook.dll' }))
    $extra = [string]$state.extraModsDir
    $win.FindName('ExtraModsDirText').Text = $(if ($extra) { $extra } else { 'nenhuma pasta escolhida' })
    $elist = $win.FindName('ExtraModsList'); $elist.Children.Clear()
    if ($extra) {
        $emods = Get-ModFiles $extra
        Add-ModRows $elist $emods ([bool](($mods + $emods) | Where-Object { $_.Enabled -and $_.Name -ieq 'ViceHook.dll' }))
    }
}

$win.FindName('BtnInstallMenu').Add_Click({
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de instalar o menu.'; return }
    try {
        $ui.Status.Text = 'Baixando o Kauê Modz Menu...'
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        $rel = Invoke-RestMethod $updateApiUrl -Headers @{ 'User-Agent' = 'Kaue-Modz' }
        $asset = $rel.assets | Where-Object { $_.name -like 'Kaue-Modz-Menu*.zip' } | Select-Object -First 1
        if (-not $asset) { throw 'menu nao encontrado na Release' }
        $tmp = Join-Path $env:TEMP ('kaue-modz-menu-' + [guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Force $tmp | Out-Null
        $zip = Join-Path $tmp 'menu.zip'
        Invoke-WebRequest $asset.browser_download_url -OutFile $zip -UseBasicParsing
        Expand-Archive $zip -DestinationPath $tmp -Force
        $src = Get-ChildItem $tmp -Directory -Recurse | Where-Object { $_.Name -eq 'mods' -and (Test-Path (Join-Path $_.FullName 'KaueModz.asi')) } | Select-Object -First 1
        if (-not $src) { throw 'estrutura do menu nao reconhecida' }
        New-Item -ItemType Directory -Force $modsDir | Out-Null
        foreach ($old in 'KaueModz.asi','KaueModz.asi.disabled','ViceHook.dll','ViceHook.dll.disabled') {
            $o = Join-Path $modsDir $old
            if (Test-Path $o) { Move-Item $o ($o + '.bak-' + (Get-Date -Format 'yyyyMMdd-HHmmss')) -Force }
        }
        if (Test-Path (Join-Path $modsDir 'KaueModz')) { Move-Item (Join-Path $modsDir 'KaueModz') (Join-Path $modsDir ('KaueModz.bak-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))) -Force }
        Copy-Item (Join-Path $src.FullName '*') $modsDir -Recurse -Force
        Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
        $win.FindName('MenuInstallText').Text = 'Kauê Modz Menu instalado na pasta de mods. Vale na próxima vez que jogar.'
        $ui.Status.Text = 'Kauê Modz Menu instalado bonitinho na pasta de mods.'
        Update-ModsPage
    } catch { [void][Windows.MessageBox]::Show("Não deu para instalar o menu:`n$($_.Exception.Message)", 'Kauê Modz', 'OK', 'Error') }
})
$win.FindName('BtnModsOpen').Add_Click({
    if (-not (Test-Path $modsDir)) { New-Item -ItemType Directory -Force $modsDir | Out-Null }
    Start-Process explorer.exe $modsDir
})
$win.FindName('BtnModsRefresh').Add_Click({ Update-ModsPage })
$win.FindName('BtnExtraModsBrowse').Add_Click({
    Add-Type -AssemblyName System.Windows.Forms
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = 'Escolha a pasta extra de mods (os mods daqui carregam primeiro)'
    if ($state.extraModsDir -and (Test-Path $state.extraModsDir)) { $dlg.SelectedPath = $state.extraModsDir }
    if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $state.extraModsDir = $dlg.SelectedPath
        try { $state | ConvertTo-Json | Set-Content $stateFile -Encoding utf8 } catch {}
        $ui.Status.Text = 'Pasta extra de mods salva.'
        Update-ModsPage
    }
})
$win.FindName('BtnModsConsole').Add_Click({
    $log = Join-Path $here 'logs\play.log'
    if (Test-Path $log) { Start-Process notepad.exe $log }
    else { $ui.Status.Text = 'Ainda não há console: jogue uma vez e volte aqui.' }
})
$win.FindName('ChkNativeMods').Add_Click({
    $state.nativeMods = $(if ($this.IsChecked) { 'on' } else { 'off' })
    try { $state | ConvertTo-Json | Set-Content $stateFile -Encoding utf8 } catch {}
    $ui.Status.Text = $(if ($this.IsChecked) { 'Mods nativos ligados.' } else { 'Mods nativos desligados: nenhum mod carrega.' })
})

# --- pasta do jogo (game-dir.txt, o mesmo arquivo que o configure.cmd escreve) ---
$gameDirFile = Join-Path $here 'game-dir.txt'
$gameExe = 'game_scarlett_master.exe'
function Get-GameDir {
    if (-not (Test-Path $gameDirFile)) { return $null }
    $d = (Get-Content $gameDirFile -TotalCount 1 -Encoding UTF8).Trim()
    if ($d -and (Test-Path (Join-Path $d $gameExe))) { $d } else { $null }
}
function Show-GameDir {
    $d = Get-GameDir
    if ($d) {
        $ui.GameDirText.Text = $d; $ui.GameDirText.ToolTip = $d
        $ui.Welcome.Visibility = 'Collapsed'; $ui.BtnPlay.IsEnabled = $true
    } else {
        $ui.GameDirText.Text = 'nenhuma pasta escolhida'
        $ui.Welcome.Visibility = 'Visible'; $ui.BtnPlay.IsEnabled = $false
    }
}
function Select-GameDir {
    Add-Type -AssemblyName System.Windows.Forms
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = "Escolha a pasta raiz do jogo (a que tem o $gameExe)"
    $dlg.ShowNewFolderButton = $false
    $cur = Get-GameDir; if ($cur) { $dlg.SelectedPath = $cur }
    if ($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return $null }
    $pick = $dlg.SelectedPath
    if (Test-Path (Join-Path $pick $gameExe)) { return $pick }
    # aceita tambem a pasta logo acima, se so uma subpasta tiver o jogo
    $sub = @(Get-ChildItem $pick -Directory -ErrorAction SilentlyContinue | Where-Object { Test-Path (Join-Path $_.FullName $gameExe) })
    if ($sub.Count -eq 1) { return $sub[0].FullName }
    throw "Não achei o $gameExe em $pick. Escolha a pasta que tem esse arquivo."
}
function Invoke-GameDirPick([System.Windows.Controls.TextBlock]$msg) {
    try {
        $d = Select-GameDir
        if (-not $d) { return }
        $d = (Resolve-Path $d).Path
        Set-Content -Path $gameDirFile -Value $d -Encoding UTF8
        $msg.Text = ''; $ui.Status.Text = 'Pasta do jogo salva.'
        Show-GameDir
    } catch { $msg.Text = $_.Exception.Message }
}
$ui.BtnWelcome.Add_Click({ Invoke-GameDirPick $ui.WelcomeStatus })
$ui.BtnGameDir.Add_Click({
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de trocar a pasta.'; return }
    Invoke-GameDirPick $ui.Status
})
$multButtons = @($ui.MultPanel.Children)

# placa de video: o DLSS FG nativo precisa de RTX 40/50; o MFG Super Motion, de NVIDIA (feito para RTX 20/30)
# ETAPA 81: o fabricante vem do codigo do hardware (bin\placa.ps1), o mesmo que o launch.ps1 usa
. (Join-Path $bin 'placa.ps1')
$gpuList = @(Get-GpuList)
if ($env:KAUEMODZ_LAUNCHER_SNAPSHOT -and $env:KAUEMODZ_LAUNCHER_FAKE_GPU) {   # so para conferir o visual
    $gpuList = @($env:KAUEMODZ_LAUNCHER_FAKE_GPU -split ' / ' | ForEach-Object { [pscustomobject]@{ Name = $_; Id = 'PCI\VEN_' + $(if ($_ -match 'NVIDIA') { '10DE' } elseif ($_ -match 'AMD|Radeon') { '1002' } else { '8086' }) } })
}
$gpuPick = Select-Gpu $gpuList
$gpu = @{
    Name   = $gpuPick.Name
    Nvidia = $gpuPick.Vendor -eq 'nvidia'
    Amd    = $gpuPick.Vendor -eq 'amd'
    Rtx50  = $gpuPick.Name -match 'GeForce RTX\s*50[5-9]0'   # ETAPA 89: so as GeForce (Quadro RTX 5000 e RTX 5000 Ada nao sao serie 50)
    Rtx40  = $gpuPick.Name -match 'RTX\s*40\d\d'
    Gtx    = $gpuPick.Vendor -eq 'nvidia' -and $gpuPick.Name -match '\bGTX\b'   # ETAPA 91: sem DLSS
}
if (-not ($gpu.Rtx40 -or $gpu.Rtx50)) {
    $ui.ModeNative.IsEnabled = $false
    $ui.NativeHint.Text = "Para RTX 40/50, é a melhor opção possível: o Frame Generation nativo da placa, sem mods. Sua placa: $($gpu.Name)."
}
# ETAPA 89: serie 50 -> o DLSS FG nativo vem primeiro, recomendado e marcado. Vai ate 6x com o driver 595.97 ou mais novo
# (DLSS 4.5). Com driver antigo o nucleo baixa sozinho para o que a placa aceitar (4x).
$gpu.Driver = 0
if ($gpu.Rtx50) {
    $win.FindName('DlssBadge').Visibility = 'Collapsed'
    $win.FindName('NativeBadge').Visibility = 'Visible'
    $title = $win.FindName('OtherGenTitle'); $grid = $win.FindName('OtherGenGrid'); $box = $ui.ModeDlss.Parent
    $box.Children.Remove($title); $box.Children.Remove($grid)
    $at = $box.Children.IndexOf($ui.ModeDlss)
    $box.Children.Insert($at, $grid); $box.Children.Insert($at + 1, $title)
    $title.Margin = '0,12,0,8'
    $ui.NativeHint.Text = 'O Frame Generation da sua RTX 50, sem mods. A melhor opção para a sua placa, de 2x a 6x.'
    try {
        # "32.0.15.9597" -> 595.97
        $dv = [string](Get-CimInstance Win32_VideoController -ErrorAction Stop | Where-Object { $_.PNPDeviceID -like 'PCI\VEN_10DE*' } | Select-Object -First 1).DriverVersion
        if ($env:KAUEMODZ_LAUNCHER_SNAPSHOT -and $env:KAUEMODZ_LAUNCHER_FAKE_DRIVER) { $dv = $env:KAUEMODZ_LAUNCHER_FAKE_DRIVER }   # so para conferir o visual
        $n = $dv -replace '\D', ''
        if ($n.Length -ge 5) { $gpu.Driver = [int]$n.Substring($n.Length - 5) }
    } catch { }
}
# ETAPA 91: GTX nao tem DLSS -> o FSR 3 FG (2x) vem recomendado e marcado. O Super Motion continua clicavel para quem quiser testar.
if ($gpu.Gtx) {
    $win.FindName('DlssBadge').Visibility = 'Collapsed'
    $win.FindName('FsrBadge').Visibility = 'Visible'
    $win.FindName('GpuWarnTitle').Text = 'Placa GTX: sem suporte oficial'
    $win.FindName('GpuWarnText').Text = "Sua placa: $($gpu.Name). O Kauê Modz é feito para RTX, e o DLSS não existe nas GTX. Para tentar, use o FSR 3 FG, Series S e 1280x720. Há relatos de FPS baixo, interiores muito escuros e, em algumas GTX, jogo quase sem imagem."
    $win.FindName('GpuWarnMore').Visibility = 'Collapsed'
    $win.FindName('GpuWarn').Visibility = 'Visible'
}
if (-not $gpu.Nvidia) {
    $ui.ModeDlss.IsEnabled = $false
    $ui.ModeDlss.ToolTip = "O MFG Super Motion usa o DLSS da NVIDIA. Sua placa: $($gpu.Name)."
}
# ETAPA 74: o VODKA so da suporte a NVIDIA. Se o Windows nao disser o nome da placa, nao avisa.
$gpuUnsupported = [bool]$gpu.Name -and -not $gpu.Nvidia -and -not $gpu.Amd
# ETAPA 80: placa AMD abre o nucleo do Larp (bin\larp-amd\larp.exe) em vez do VODKA. Geradores: MVFG (ate 6x) e FSR (2x).
if ($gpu.Amd) {
    $win.FindName('GpuWarnTitle').Text = 'Placa AMD: EXPERIMENTAL — não testado numa AMD de verdade'
    $win.FindName('GpuWarnText').Text = "Sua placa: $($gpu.Name). O VODKA só funciona em NVIDIA, então o launcher usa o núcleo larp-amd 4.7.3 (recompilado, não é binário oficial). NÃO testamos numa placa AMD real: pode crashar, ter estradas pretas/sombras em blocos e precisar do preset Fraco. Se fechar, mande a pasta logs."
    $win.FindName('GpuWarnMore').Visibility = 'Collapsed'
    $win.FindName('GpuWarn').Visibility = 'Visible'
    foreach ($n in 'ModeDlss', 'PresetBox', 'OtherGenTitle', 'ModeNative') { $win.FindName($n).Visibility = 'Collapsed' }
    $ui.ModeMvfg.Visibility = 'Visible'
    if (Test-Path (Join-Path $bin 'larp-amd\xess\libxess_fg.dll')) { $ui.ModeXess.Visibility = 'Visible'; $win.FindName('MvfgBadge').Visibility = 'Collapsed'; $win.FindName('OtherGenGrid').Columns = 3 }   # ETAPA 102: XeSS FG (Intel), no nucleo AMD 4.7.3
    $win.FindName("PlayHint").Text = "Escolha como jogar e clique em JOGAR. O F10 dentro do jogo ajusta o resto na hora."
}
if ($gpuUnsupported) {
    $win.FindName('GpuWarnText').Text = "Sua placa: $($gpu.Name). RISCO ALTO: Intel (Arc ou integrada) não é suportada nesta beta — o jogo costuma fechar sozinho ao compilar os shaders, com qualquer gerador. XeSS aqui é só gerador no núcleo AMD, não caminho Intel testado."
    $win.FindName('GpuWarn').Visibility = 'Visible'
}

function Get-Mode { if ($ui.ModeDlss.IsChecked) { 'dlss' } elseif ($ui.ModeNative.IsChecked) { 'native' } elseif ($ui.ModeFsr.IsChecked) { 'fsr' } elseif ($ui.ModeXess.IsChecked) { 'xess' } else { 'mvfg' } }
function Get-Mult { ($multButtons | Where-Object { $_.IsChecked } | Select-Object -First 1).Tag }

function Update-Ui {
    $mode = Get-Mode
    $ui.PresetBox.IsEnabled = ($mode -eq 'dlss')
    $ui.PresetBox.Opacity = if ($mode -eq 'dlss') { 1 } else { 0.4 }
    foreach ($b in $multButtons) {
        $only2x = ($mode -in 'fsr', 'xess') -or ($mode -eq 'native' -and -not $gpu.Rtx50)
        if ($gpu.Amd) { $win.FindName('Mult4Badge').Visibility = $(if ($only2x) { 'Collapsed' } else { 'Visible' }) }   # ETAPA 103: no XeSS e no FSR so existe 2x
        $b.IsEnabled = (-not $only2x -or $b.Tag -eq '2x')
        if ($only2x -and $b.Tag -eq '2x') { $b.IsChecked = $true }
        # 5x e 6x: MFG Super Motion, MVFG na AMD e, desde a ETAPA 89, o DLSS FG nativo da RTX 50
        if ($mode -ne 'dlss' -and -not ($gpu.Rtx50 -and $mode -eq 'native') -and -not ($gpu.Amd -and $mode -eq 'mvfg') -and ($b.Tag -eq '5x' -or $b.Tag -eq '6x')) {
            $b.IsEnabled = $false
            if ($b.IsChecked) { ($multButtons | Where-Object { $_.Tag -eq $(if ($only2x) { '2x' } else { '4x' }) }).IsChecked = $true }
        }
    }
    # ETAPA 104: desligada, o gerador e o multiplicador ficam guardados, so apagados
    $fgOn = -not $ui.FgOff.IsChecked
    $ui.GenBox.IsEnabled = $fgOn; $ui.MultPanel.IsEnabled = $fgOn
    if (-not $fgOn) { $ui.MultHint.Text = 'Geração de quadros desligada: só os quadros reais do jogo, com a menor latência.'; return }
    $ui.MultHint.Text = switch ($mode) {
        'fsr'  { 'O FSR gera só 1 quadro a cada quadro do jogo: fica em 2x.' }
        'xess' { 'O XeSS fica em 2x nas placas AMD: é o limite da própria Intel. Para 3x a 6x, use o MVFG.' }
        'native' { if ($gpu.Rtx50 -and $gpu.Driver -gt 0 -and $gpu.Driver -lt 59597) { "5x e 6x precisam do driver NVIDIA 595.97 ou mais novo. O seu é o $([int][math]::Floor($gpu.Driver / 100)).$('{0:00}' -f ($gpu.Driver % 100)): o jogo fica em até 4x." } elseif ($gpu.Rtx50) { 'RTX 50: de 2x a 6x. Quanto menos, mais limpa a imagem gerada e menor a latência.' } else { 'RTX 40: o DLSS FG nativo gera 1 quadro por quadro (2x).' } }
        'dlss' { 'Até 6x no MFG Super Motion. Quanto menos, mais limpa a imagem gerada e menor a latência.' }
        default { 'Até 6x no MVFG. Quanto menos, mais limpa a imagem gerada e menor a latência.' }
    }
}

# estado inicial
# ETAPA 89: na serie 50 o padrao e o nativo. Quem ja tinha escolhido antes passa uma vez; depois vale a escolha da pessoa.
if ($gpu.Rtx50 -and -not $state.rtx50_native) { $state.mode = 'native'; $state.rtx50_native = $true }
# ETAPA 91: nas GTX, o FSR; tambem passa uma vez so
if ($gpu.Gtx -and -not $state.gtx_fsr) { $state.mode = 'fsr'; $state.gtx_fsr = $true }
switch ($state.mode) { 'mvfg' { $ui.ModeDlss.IsChecked = $true } 'fsr' { $ui.ModeFsr.IsChecked = $true } 'native' { $ui.ModeNative.IsChecked = $true } default { $ui.ModeDlss.IsChecked = $true } }
if (-not $ui.ModeNative.IsEnabled -and $ui.ModeNative.IsChecked) { $ui.ModeDlss.IsChecked = $true }
if (-not $ui.ModeDlss.IsEnabled -and $ui.ModeDlss.IsChecked) { if ($gpu.Amd) { if ($state.mode -ne 'mvfg' -and $ui.ModeXess.Visibility -eq 'Visible') { $ui.ModeXess.IsChecked = $true } else { $ui.ModeMvfg.IsChecked = $true } } else { $ui.ModeFsr.IsChecked = $true } }
if ($state.mode -eq 'xess' -and $ui.ModeXess.Visibility -eq 'Visible') { $ui.ModeXess.IsChecked = $true }
if ($state.preset -eq 'A') { $ui.PresetA.IsChecked = $true } else { $ui.PresetC.IsChecked = $true }
if ($state.console -eq 'X') { $ui.ConX.IsChecked = $true } else { $ui.ConS.IsChecked = $true }
# esquema de controles (icones no jogo): pc = padrao, playstation, xbox
switch ([string]$state.controlScheme) { 'playstation' { $ui.CtrlPlayStation.IsChecked = $true } 'xbox' { $ui.CtrlXbox.IsChecked = $true } default { $ui.CtrlPc.IsChecked = $true; $state.controlScheme = 'pc' } }
function Get-ControlScheme { if ($ui.CtrlPlayStation.IsChecked) { 'playstation' } elseif ($ui.CtrlXbox.IsChecked) { 'xbox' } else { 'pc' } }
foreach ($pair in @(@($ui.CtrlPc,'PC'), @($ui.CtrlPlayStation,'PlayStation'), @($ui.CtrlXbox,'Xbox'))) {
    $pair[0].Tag = $pair[1]
    $pair[0].Add_Checked({
        $state.controlScheme = Get-ControlScheme
        try { $state | ConvertTo-Json | Set-Content $stateFile -Encoding utf8 } catch {}
        $ui.Status.Text = "Esquema de controles: $($this.Tag). Os ícones do jogo trocam na próxima vez que jogar."
    })
}
($multButtons | Where-Object { $_.Tag -eq $state.mult } | Select-Object -First 1 | ForEach-Object { $_.IsChecked = $true })
if (-not (Get-Mult)) { $multButtons[2].IsChecked = $true }   # 4x, o recomendado
foreach ($r in @($ui.ModeDlss, $ui.ModeNative, $ui.ModeMvfg, $ui.ModeXess, $ui.ModeFsr, $ui.FgOn, $ui.FgOff)) { $r.Add_Checked({ Update-Ui }) }
if ($state.fg -eq 'off') { $ui.FgOff.IsChecked = $true }   # ETAPA 104
Update-Ui
Show-GameDir
if ($env:KAUEMODZ_LAUNCHER_PAGE -eq 'mods') { $win.FindName('NavMods').IsChecked = $true }
if ($env:KAUEMODZ_LAUNCHER_PAGE -eq 'fixes') { $win.FindName('NavFixes').IsChecked = $true }   # so para conferir o visual
if ($env:KAUEMODZ_LAUNCHER_PAGE -eq 'about') { $win.FindName('NavAbout').IsChecked = $true }   # so para conferir o visual
if ($env:KAUEMODZ_LAUNCHER_PAGE -eq 'guidefim') { $win.FindName('NavGuide').IsChecked = $true; $win.FindName('PageGuide').ScrollToEnd() }   # so para conferir o visual
if ($env:KAUEMODZ_LAUNCHER_FORCE_WELCOME) { $ui.Welcome.Visibility = 'Visible' }   # so para conferir o visual

# ETAPA 66: orientacao do arquivo de paginacao. A janela so aparece na primeira vez; depois fica na aba Orientacoes.
function Get-PagefileText {
    try {
        $use = @(Get-CimInstance Win32_PageFileUsage -ErrorAction Stop | ForEach-Object { $_.Name.Substring(0, 2).ToUpper() } | Sort-Object -Unique)
        if ($use.Count -eq 0) { return 'No seu PC: o arquivo de paginação está desligado. Ligue no C: seguindo os passos abaixo.' }
        $drv = $use -join ', '
        if ($use.Count -eq 1 -and $use[0] -eq 'C:') { return 'No seu PC: o arquivo de paginação já está só no C:. Tudo certo.' }
        if ($use -contains 'C:') { return "No seu PC: o arquivo de paginação está em $drv. O ideal é deixar só no C:." }
        return "No seu PC: o arquivo de paginação está em $drv, fora do C:. Recomendado trocar seguindo os passos abaixo."
    } catch { return '' }
}
$pfText = Get-PagefileText
$win.FindName('GuidePagefile').Text = $pfText; $win.FindName('GuidePagefilePop').Text = $pfText
$guide = $win.FindName('Guide')
if (-not $state.guide_seen) { $guide.Visibility = 'Visible' }
if ($env:KAUEMODZ_LAUNCHER_SNAPSHOT) { $guide.Visibility = $(if ($env:KAUEMODZ_LAUNCHER_FORCE_GUIDE) { 'Visible' } else { 'Collapsed' }) }   # so para conferir o visual
$hideGuide = {
    $guide.Visibility = 'Collapsed'
    if (-not $state.guide_seen) { $state.guide_seen = $true; try { $state | ConvertTo-Json | Set-Content $stateFile -Encoding utf8 } catch {} }
}
$win.FindName('BtnGuideOk').Add_Click({ & $hideGuide })
$win.FindName('BtnGuideAll').Add_Click({ & $hideGuide; $win.FindName('NavGuide').IsChecked = $true })

if ($env:KAUEMODZ_LAUNCHER_PAGE -eq 'guide') { $win.FindName('NavGuide').IsChecked = $true }   # so para conferir o visual

function Set-IniValue([string]$path, [string]$key, [string]$value, [string]$sep) {
    # v1.1 beta: settings apagado/enxuto nao mata mais o botao Jogar: cria arquivo/chave que faltar
    if (-not (Test-Path $path)) {
        New-Item -ItemType Directory -Force (Split-Path $path) | Out-Null
        [IO.File]::WriteAllText($path, "[picture]`r`n$key$sep$value`r`n"); return
    }
    $text = [IO.File]::ReadAllText($path)
    $pattern = '(?m)^' + [regex]::Escape($key) + '\s*=[^\r\n]*'
    if ([regex]::IsMatch($text, $pattern)) { $text = [regex]::Replace($text, $pattern, "$key$sep$value") }
    elseif ($text -match '(?m)^\[picture\]') { $text = [regex]::Replace($text, '(?m)^(\[picture\][^\r\n]*)', "`$1`r`n$key$sep$value", 1) }
    else { $text = $text.TrimEnd() + "`r`n$key$sep$value`r`n" }
    [IO.File]::WriteAllText($path, $text)
}

function Test-GameOpen { [bool](Get-Process vodka, larp, game_scarlett_master -ErrorAction SilentlyContinue) }   # v1.1 beta: inclui o processo do jogo

# --- ETAPA 44: pagina Graficos Avancados ---
# bin\graficos-avancados.txt: secao|chave|nome|valor1;valor2;...|descricao (tirado do codigo do VODKA).
# Grava no data\7952987A\settings.ini a chave da secao certa; a que nao existir e acrescentada no fim da secao.
$graphicsFile = Join-Path $bin 'graficos-avancados.txt'
$valueNames = @{ 'default' = 'padrão do jogo'; 'off' = 'desligado'; 'on' = 'ligado'; 'native' = 'nativo'; 'quality' = 'qualidade'
    'balanced' = 'equilibrado'; 'performance' = 'desempenho'; 'ultra performance' = 'ultra desempenho'; 'ultra quality' = 'ultra qualidade'
    'low' = 'baixo'; 'medium' = 'médio'; 'high' = 'alto'; 'ultra' = 'ultra'; 'full' = 'completo'; 'borderless' = 'sem bordas'
    'windowed' = 'janela'; '1 level down' = '1 nível abaixo'; '2 levels down' = '2 níveis abaixo'; 'dlss' = 'DLSS'; 'fsr' = 'FSR'
    'xess' = 'XeSS'; 'rcas' = 'RCAS'; 'cas' = 'CAS'; 'boost' = 'boost' }
# ETAPA 80: opcoes que so o VODKA tem (nao aparecem com placa AMD, que usa o Larp)
$vodkaOnly = 'aim_vignette', 'crowd_density', 'display_mode', 'draw_scale', 'ray_reconstruction', 'traffic_density', 'upscaler_sharpener'
function Get-ValueName([string]$v) { if ($valueNames.ContainsKey($v)) { $valueNames[$v] } else { $v } }

function Read-IniValues([string]$path) {
    $out = @{}; $sec = ''
    if (-not (Test-Path $path)) { return $out }
    foreach ($line in [IO.File]::ReadAllLines($path)) {
        if ($line -match '^\s*\[([^\]]+)\]') { $sec = $Matches[1].Trim(); continue }
        if ($line -match '^\s*([A-Za-z0-9_]+)\s*=\s*(.*?)\s*$') { $out["$sec|$($Matches[1])"] = $Matches[2] }
    }
    $out
}

function Set-IniKey([string]$path, [string]$section, [string]$key, [string]$value) {
    $lines = New-Object System.Collections.Generic.List[string]
    if (Test-Path $path) { [IO.File]::ReadAllLines($path) | ForEach-Object { $lines.Add($_) } }
    $sec = ''; $secEnd = -1; $found = $false
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match '^\s*\[([^\]]+)\]') { $sec = $Matches[1].Trim(); if ($sec -eq $section) { $secEnd = $i }; continue }
        if ($sec -eq $section) {
            if ($lines[$i] -match ('^\s*' + [regex]::Escape($key) + '\s*=')) { $lines[$i] = "$key = $value"; $found = $true; break }
            if ($lines[$i].Trim()) { $secEnd = $i }
        }
    }
    if (-not $found) {
        if ($secEnd -lt 0) { $lines.Add(''); $lines.Add("[$section]"); $lines.Add(''); $lines.Add("$key = $value") }
        else { $lines.Insert($secEnd + 1, ''); $lines.Insert($secEnd + 2, "$key = $value") }
    }
    [IO.File]::WriteAllText($path, (($lines -join "`r`n") + "`r`n"))
}

# ETAPA 45: cada opcao numa categoria (a ordem da lista e a ordem na tela)
$graphicsCategories = @(
    @('video',  'VÍDEO E TELA',              'Resolução, janela, HDR e limite de FPS.', 'Vídeo e tela'),
    @('upscale','UPSCALE E NITIDEZ',         'DLSS/FSR, modo do upscaler, nitidez e anti-aliasing.', 'Upscale e nitidez'),
    @('perf',   'DESEMPENHO E LATÊNCIA',     'Reflex, memória de vídeo, distância de desenho e densidade.', 'Desempenho e latência'),
    @('camera', 'CÂMERA E EFEITOS DE TELA',  'Primeira pessoa, desfoques, vinhetas e lens flare.', 'Câmera e efeitos'),
    @('light',  'ILUMINAÇÃO',                'Iluminação global, volumétricos e oclusão.', 'Iluminação'),
    @('shadow', 'SOMBRAS',                   'Sombras do sol, das luzes e da vegetação.', 'Sombras'),
    @('rt',     'RAY TRACING',               'Sombras com ray tracing e a estrutura RT.', 'Ray tracing'),
    @('texture','TEXTURAS',                  'Qualidade e distância das texturas.', 'Texturas'),
    @('detail', 'DETALHES E DISTÂNCIA',      'Objetos, vegetação, veículos e superfícies.', 'Detalhes e distância'),
    @('water',  'REFLEXOS E ÁGUA',           'Espelhos, reflexos e a água.', 'Reflexos e água'),
    @('people', 'PERSONAGENS E PARTÍCULAS',  'Pelo, cabelo e partículas.', 'Personagens e partículas'),
    @('other',  'OUTROS',                    '', 'Outros')
)
function Get-GraphicsCategory([string]$k) {
    switch -regex ($k) {
        '^(resolution|display_mode|hdr|frame_rate|sync_interval|desired_fps|gamma)$' { return 'video' }
        '^(upscaler.*|ray_reconstruction|scaling_mode|taa|sharpen_intensity|manual_mip_bias|map_msaa|exposure)$' { return 'upscale' }
        '^(reflex|texture_detail|draw_scale|crowd_density|traffic_density|async_compute_enabled|transfer_queues_enabled|vrs_enabled|graphics_quality_preset)$' { return 'perf' }
        '^(first_person|depth_of_field|vignette|aim_vignette|dark_edges|heat_haze|motion_blur.*|lens_flares.*)$' { return 'camera' }
        '^(rt_.*|bvh_quality)$' { return 'rt' }
        'shadow' { return 'shadow' }
        '^(global_illumination_quality|lighting_quality|volumetrics.*|subsurface_scatter_quality|alpha_transmission|timecycle_quality|ssro_sample_count)$' { return 'light' }
        '^(water_.*|mirror_quality|reflection_quality)$' { return 'water' }
        '^(texture_.*|tex_lod_.*|decoration_resolution_shift|max_tex_upgrades_per_frame|.*_max_texture_quality)$' { return 'texture' }
        '^(particle_quality|fur_display_quality|hair_.*)$' { return 'people' }
        '^(lod_scale|grass_lod|small_cull_threshold|tessellation|tree_.*|imposter_quality|vehicle_.*|pom_quality|decal_quality|deepsurface_quality|damage_models_enabled)$' { return 'detail' }
        default { return 'other' }
    }
}

$script:graphicsBuilt = $false
$script:graphicsTab = 'video'
function Update-GraphicsPage {
    # ETAPA 46: abas horizontais por categoria; a lista mostra so a aba escolhida
    $tabs = $win.FindName('GraphicsTabs')
    if (-not $script:graphicsBuilt) {
        $tabs.Children.Clear()
        foreach ($cat in $graphicsCategories) {
            if ($cat[0] -eq 'other') { continue }
            $rb = New-Object Windows.Controls.RadioButton -Property @{ GroupName = 'gtab'; Style = $win.FindResource('Pill'); Tag = $cat[0]; Margin = '0,0,8,8' }
            $rb.Content = New-Object Windows.Controls.TextBlock -Property @{ Text = $cat[3]; FontWeight = 'SemiBold'; FontSize = 13 }
            if ($cat[0] -eq $script:graphicsTab) { $rb.IsChecked = $true }
            $rb.Add_Checked({ param($s, $e) $script:graphicsTab = $s.Tag; Update-GraphicsPage })
            $tabs.Children.Add($rb) | Out-Null
        }
        $script:graphicsBuilt = $true
    }
    $list = $win.FindName('GraphicsList'); $list.Children.Clear()
    $win.FindName('GraphicsScroll').ScrollToTop()
    if (-not (Test-Path $graphicsFile)) { $list.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = 'Falta o bin\graficos-avancados.txt.'; Foreground = '#FF6B6B' })) | Out-Null; return }
    $values = Read-IniValues $settingsIni
    $cat = $graphicsCategories | Where-Object { $_[0] -eq $script:graphicsTab } | Select-Object -First 1
    if ($cat -and $cat[2]) { $list.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = $cat[2]; FontSize = 12; Foreground = '#7C7C8E'; Margin = '2,0,0,10' })) | Out-Null }
    foreach ($row in [IO.File]::ReadAllLines($graphicsFile, [Text.Encoding]::UTF8)) {
        $f = $row -split '\|', 5; if ($f.Count -lt 5) { continue }
        if ((Get-GraphicsCategory $f[1]) -ne $script:graphicsTab) { continue }
        $sec, $key, $label, $choiceText, $about = $f
        if ($gpu.Amd -and $key -in $vodkaOnly) { continue }
        $opts = @('default') + @($choiceText -split ';' | Where-Object { $_ })
        $cur = $values["$sec|$key"]; if (-not $cur) { $cur = 'default' }
        if ($opts -notcontains $cur) { $opts += $cur }

        $card = New-Object Windows.Controls.Border -Property @{ Background = '#121218'; BorderBrush = '#2A2A36'; BorderThickness = 1; CornerRadius = 8; Padding = '14,10'; Margin = '0,0,0,6' }
        $g = New-Object Windows.Controls.Grid
        $c0 = New-Object Windows.Controls.ColumnDefinition; $c0.Width = '*'
        $c1 = New-Object Windows.Controls.ColumnDefinition; $c1.Width = 'Auto'
        $g.ColumnDefinitions.Add($c0); $g.ColumnDefinitions.Add($c1)
        $txt = New-Object Windows.Controls.StackPanel -Property @{ Margin = '0,0,14,0' }
        $nameRow = New-Object Windows.Controls.WrapPanel
        $nameRow.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = $label; FontSize = 14; FontWeight = 'SemiBold'; Foreground = '#F2F2F5'; Margin = '0,0,8,0' })) | Out-Null
        if ($sec -eq 'untested') {
            $tag = New-Object Windows.Controls.Border -Property @{ BorderBrush = '#5A1A1A'; BorderThickness = 1; CornerRadius = 4; Padding = '5,0'; VerticalAlignment = 'Center'; ToolTip = 'O jogo lê esta opção, mas o efeito dela neste port não foi confirmado.' }
            $tag.Child = New-Object Windows.Controls.TextBlock -Property @{ Text = 'NÃO TESTADO'; FontSize = 9.5; FontWeight = 'Bold'; Foreground = '#A3A3B5' }
            $nameRow.Children.Add($tag) | Out-Null
        }
        $txt.Children.Add($nameRow) | Out-Null
        $txt.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = $about; FontSize = 12; Foreground = '#A3A3B5'; TextWrapping = 'Wrap'; Margin = '0,2,0,0' })) | Out-Null
        $g.Children.Add($txt) | Out-Null

        if ($key -eq 'resolution') {
            # ETAPA 100: todas as resolucoes a vista, cada uma num botao
            $sizes = New-Object Windows.Controls.WrapPanel -Property @{ Margin = '0,10,0,0' }
            $info = @{ Sec = $sec; Key = $key; Label = $label }
            foreach ($o in $opts) {
                $name = $sizeNames[$o]; if (-not $name) { $name = $o }
                $sub = $(if ($o -eq 'default') { 'do jogo' } elseif ($name -eq $o) { 'personalizada' } else { $o })
                $rb = New-Object Windows.Controls.RadioButton -Property @{ GroupName = 'gres'; Style = $win.FindResource('Pill'); Tag = @($info, $o); Margin = '0,0,8,0'; MinWidth = 96 }
                $sp = New-Object Windows.Controls.StackPanel
                $sp.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = $name; FontWeight = 'SemiBold'; FontSize = 13; HorizontalAlignment = 'Center' })) | Out-Null
                $sp.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = $sub; FontSize = 11; Foreground = '#A3A3B5'; HorizontalAlignment = 'Center' })) | Out-Null
                $rb.Content = $sp
                if ($o -eq $cur) { $rb.IsChecked = $true }
                $rb.Add_Checked({ param($s, $e) Set-GraphicsResolution $s.Tag[0] $s.Tag[1] })
                $sizes.Children.Add($rb) | Out-Null
            }
            $txt.Children.Add($sizes) | Out-Null
            $txt.Margin = '0'
            $card.Child = $g
            $list.Children.Add($card) | Out-Null
            continue
        }
        $pick = New-Object Windows.Controls.StackPanel -Property @{ Orientation = 'Horizontal'; VerticalAlignment = 'Center' }
        [Windows.Controls.Grid]::SetColumn($pick, 1)
        $prev = New-Object Windows.Controls.Button -Property @{ Content = '‹'; Width = 34; FontSize = 16; Style = $win.FindResource('Btn'); Padding = '0' }
        $val = New-Object Windows.Controls.TextBlock -Property @{ Width = 150; TextAlignment = 'Center'; VerticalAlignment = 'Center'; FontSize = 13; FontWeight = 'SemiBold' }
        $next = New-Object Windows.Controls.Button -Property @{ Content = '›'; Width = 34; FontSize = 16; Style = $win.FindResource('Btn'); Padding = '0' }
        $info = @{ Sec = $sec; Key = $key; Label = $label; Opts = $opts; Index = [array]::IndexOf($opts, $cur); Val = $val }
        $val.Text = Get-ValueName $cur
        $val.Foreground = $(if ($cur -eq 'default') { '#A3A3B5' } else { '#FF4D4D' })
        $prev.Tag = @($info, -1); $next.Tag = @($info, 1)
        foreach ($b in $prev, $next) { $b.Add_Click({ param($s, $e) Step-GraphicsValue $s.Tag[0] $s.Tag[1] }) }
        $pick.Children.Add($prev) | Out-Null; $pick.Children.Add($val) | Out-Null; $pick.Children.Add($next) | Out-Null
        $g.Children.Add($pick) | Out-Null
        $card.Child = $g
        $list.Children.Add($card) | Out-Null
    }
}

# ETAPA 100
$sizeNames = @{ 'default' = 'Padrão'; '1280x720' = '720p'; '1664x936' = '936p'; '1920x1080' = '1080p'; '2560x1440' = '2K'; '3840x2160' = '4K' }
function Set-GraphicsResolution($info, [string]$v) {
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de mudar a resolução aqui (ou use o F10 dentro do jogo).'; Update-GraphicsPage; return }
    try {
        Set-IniKey $settingsIni $info.Sec $info.Key $v
        $ui.Status.Text = "Salvo: $($info.Label) = $(if ($v -eq 'default') { 'padrão do jogo' } else { $v })"
    } catch { $ui.Status.Text = "Não deu para salvar: $($_.Exception.Message)" }
}

function Step-GraphicsValue($info, [int]$dir) {
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de mudar os gráficos aqui (ou use o F10 dentro do jogo).'; return }
    $n = $info.Opts.Count
    $info.Index = ($info.Index + $dir + $n) % $n
    $v = $info.Opts[$info.Index]
    try {
        Set-IniKey $settingsIni $info.Sec $info.Key $v
        # v1.1 beta: frame_rate unico - options.ini (que vira LARP_FRAME_RATE) acompanha a aba/F10
        if ($info.Key -eq 'frame_rate' -and $v -in '30','40','60') { try { Set-IniValue (Join-Path $here 'options.ini') 'frame_rate' $v ' = ' } catch {} }
        $info.Val.Text = Get-ValueName $v
        $info.Val.Foreground = $(if ($v -eq 'default') { '#A3A3B5' } else { '#FF4D4D' })
        $ui.Status.Text = "Salvo: $($info.Label) = $(Get-ValueName $v)"
    } catch { $ui.Status.Text = "Não deu para salvar: $($_.Exception.Message)" }
}

function Get-HagsState {
    # ETAPA 32: pergunta ao driver (D3DKMT, WDDM 2.7) se o Agendamento de GPU esta ligado de verdade.
    # So o registro (HwSchMode) dava falso "desligado" quando o valor nao existe (ligado por padrao no Windows 11).
    # 'on' | 'off' | 'reboot' (ligado nas configuracoes, falta reiniciar) | 'unknown'
    $reg = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' -Name HwSchMode -ErrorAction SilentlyContinue).HwSchMode
    $live = $null
    try {
        if (-not ('StivenHags' -as [type])) {
            Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class StivenHags {
    [StructLayout(LayoutKind.Sequential)] struct ADAPTERINFO { public uint hAdapter; public uint LuidLow; public int LuidHigh; public uint NumOfSources; public int Precise; }
    [StructLayout(LayoutKind.Sequential)] struct ENUM2 { public uint NumAdapters; public IntPtr pAdapters; }
    [StructLayout(LayoutKind.Sequential)] struct QUERY { public uint hAdapter; public int Type; public IntPtr pData; public uint Size; }
    [StructLayout(LayoutKind.Sequential)] struct CLOSE { public uint hAdapter; }
    [DllImport("gdi32.dll")] static extern int D3DKMTEnumAdapters2(ref ENUM2 e);
    [DllImport("gdi32.dll")] static extern int D3DKMTQueryAdapterInfo(ref QUERY q);
    [DllImport("gdi32.dll")] static extern int D3DKMTCloseAdapter(ref CLOSE c);
    // -1: nenhum adaptador respondeu; 0: suportado e desligado; 1: ligado
    public static int Query() {
        ENUM2 e = new ENUM2();
        if (D3DKMTEnumAdapters2(ref e) != 0 || e.NumAdapters == 0) return -1;
        int sz = Marshal.SizeOf(typeof(ADAPTERINFO));
        e.pAdapters = Marshal.AllocHGlobal(sz * (int)e.NumAdapters);
        int result = -1;
        try {
            if (D3DKMTEnumAdapters2(ref e) != 0) return -1;
            IntPtr caps = Marshal.AllocHGlobal(4);
            try {
                for (int i = 0; i < e.NumAdapters; i++) {
                    ADAPTERINFO a = (ADAPTERINFO)Marshal.PtrToStructure(new IntPtr(e.pAdapters.ToInt64() + i * sz), typeof(ADAPTERINFO));
                    Marshal.WriteInt32(caps, 0);
                    QUERY q = new QUERY(); q.hAdapter = a.hAdapter; q.Type = 70; q.pData = caps; q.Size = 4;   // KMTQAITYPE_WDDM_2_7_CAPS
                    if (D3DKMTQueryAdapterInfo(ref q) == 0) {
                        int v = Marshal.ReadInt32(caps);
                        if ((v & 1) != 0) { if ((v & 2) != 0) result = 1; else if (result < 0) result = 0; }   // HwSchSupported, HwSchEnabled
                    }
                    CLOSE c = new CLOSE(); c.hAdapter = a.hAdapter; D3DKMTCloseAdapter(ref c);
                }
            } finally { Marshal.FreeHGlobal(caps); }
        } finally { Marshal.FreeHGlobal(e.pAdapters); }
        return result;
    }
}
'@
        }
        $live = [StivenHags]::Query()
    } catch { $live = $null }
    if ($env:KAUEMODZ_LAUNCHER_FAKE_HAGS) { return $env:KAUEMODZ_LAUNCHER_FAKE_HAGS }   # so para testar os avisos
    if ($live -eq 1) { return 'on' }
    if ($live -eq 0) { if ($reg -eq 2) { return 'reboot' } else { return 'off' } }
    # o driver nao respondeu: so o registro decide, e so 1 (desligado de proposito) conta como desligado
    if ($reg -eq 2) { return 'on' }
    if ($reg -eq 1) { return 'off' }
    return 'unknown'
}


# --- v1.1 beta: presets graficos nomeados (so chaves confirmadas no settings do nucleo) ---
function Get-VramGB {
    try {
        $base = 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}'
        $best = 0
        foreach ($k in Get-ChildItem $base -ErrorAction SilentlyContinue) {
            $pr = Get-ItemProperty $k.PSPath -ErrorAction SilentlyContinue
            if ($pr.DriverDesc -and $gpu.Name -and $pr.DriverDesc -like "*$($gpu.Name)*" -and $pr.'HardwareInformation.qwMemorySize') {
                $gb = [math]::Round([int64]$pr.'HardwareInformation.qwMemorySize' / 1GB)
                if ($gb -gt $best) { $best = $gb }
            }
        }
        return $best
    } catch { return 0 }
}
function Get-RamGB { try { [math]::Round((Get-CimInstance Win32_ComputerSystem -ErrorAction Stop).TotalPhysicalMemory / 1GB) } catch { 0 } }
$script:vramGB = Get-VramGB; $script:ramGB = Get-RamGB
$script:suggestedPreset = if ($gpu.Gtx -or ($script:vramGB -gt 0 -and $script:vramGB -le 6) -or ($script:ramGB -gt 0 -and $script:ramGB -le 20)) { 'Fraco' }
    elseif ($script:vramGB -ge 16 -and $script:ramGB -ge 30) { 'Ultra' }
    elseif ($script:vramGB -ge 12) { 'Forte' } else { 'Equilibrado' }
try {
    $hw = @(); if ($script:vramGB -gt 0) { $hw += "$($script:vramGB) GB de VRAM" }; if ($script:ramGB -gt 0) { $hw += "$($script:ramGB) GB de RAM" }
    $win.FindName('GfxPresetHint').Text = "Um clique ajusta console, resolução, upscaler, nitidez, texturas, limite de FPS e multiplicador num conjunto coerente (só opções confirmadas). Para o seu PC$(if ($hw) { ' (' + ($hw -join ', ') + ')' }): recomendado o preset $($script:suggestedPreset). Depois dá para refinar no F10 e em Gráficos Avançados. FPS gerado não é FPS real: o F9 mostra os dois."
} catch {}
function Apply-GraphicsPreset([string]$name) {
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de aplicar o preset gráfico.'; return }
    $up = if ($gpu.Amd -or $gpu.Gtx) { 'fsr' } else { 'dlss' }
    $defs = @{
        'Fraco'       = @{ console='S'; res='1664x936';  mode='performance';   sharp='0.6'; tex='1 level down'; reflex='on';    fps='40'; budget='2000';    mult='2x'; draw='60%';  crowd='50%';  traffic='50%' }
        'Equilibrado' = @{ console='S'; res='1920x1080'; mode='balanced';      sharp='0.5'; tex='default';      reflex='boost'; fps='60'; budget='default'; mult='4x'; draw='100%'; crowd='100%'; traffic='100%' }
        'Forte'       = @{ console='X'; res='2560x1440'; mode='quality';       sharp='0.4'; tex='full';         reflex='boost'; fps='60'; budget='default'; mult='4x'; draw='125%'; crowd='100%'; traffic='100%' }
        'Ultra'       = @{ console='X'; res='2560x1440'; mode='ultra quality'; sharp='0.2'; tex='full';         reflex='boost'; fps='60'; budget='default'; mult='4x'; draw='150%'; crowd='125%'; traffic='125%' }
    }
    $d = $defs[$name]; if (-not $d) { return }
    if ($name -in 'Forte','Ultra' -and $script:vramGB -gt 0 -and $script:vramGB -le 8) {
        if ([Windows.MessageBox]::Show("Sua placa tem $($script:vramGB) GB de VRAM. O preset $name (Series X + $($d.res)) costuma encher a VRAM e derrubar o FPS depois de alguns minutos.`n`nAplicar mesmo assim?", 'Kauê Modz', 'YesNo', 'Warning', 'No') -ne 'Yes') { return }
    }
    try {
        # backup do settings antes de mexer no conjunto
        if (Test-Path $settingsIni) { Copy-Item $settingsIni "$settingsIni.bak-pre-preset" -Force -ErrorAction SilentlyContinue }
        Set-IniKey $settingsIni 'picture' 'resolution' $d.res
        Set-IniKey $settingsIni 'picture' 'upscaler' $up
        Set-IniKey $settingsIni 'picture' 'upscaler_mode' $d.mode
        Set-IniKey $settingsIni 'picture' 'upscaler_sharpening' $d.sharp
        Set-IniKey $settingsIni 'picture' 'texture_detail' $d.tex
        Set-IniKey $settingsIni 'picture' 'reflex' $(if ($gpu.Amd) { 'default' } else { $d.reflex })
        Set-IniKey $settingsIni 'picture' 'frame_rate' $d.fps
        if (-not $gpu.Amd) {
            Set-IniKey $settingsIni 'picture' 'draw_scale' $d.draw
            Set-IniKey $settingsIni 'picture' 'crowd_density' $d.crowd
            Set-IniKey $settingsIni 'picture' 'traffic_density' $d.traffic
        }
        Set-IniValue (Join-Path $here 'options.ini') 'frame_rate' $d.fps ' = '
        Set-IniValue (Join-Path $here 'options.ini') 'stream_budget' $d.budget ' = '
        if ($d.console -eq 'X') { $ui.ConX.IsChecked = $true } else { $ui.ConS.IsChecked = $true }
        $modeNow = Get-Mode
        $mult = if ($modeNow -in 'fsr','xess') { '2x' } else { $d.mult }
        ($multButtons | Where-Object { $_.Tag -eq $mult } | Select-Object -First 1 | ForEach-Object { $_.IsChecked = $true })
        if ($name -eq 'Fraco') { $ui.PresetC.IsChecked = $true } else { $ui.PresetA.IsChecked = $true }
        $state.gfxPreset = $name; $state.console = $d.console; $state.mult = $mult
        try { $state | ConvertTo-Json | Set-Content $stateFile -Encoding utf8 } catch {}
        Update-Ui
        $ui.Status.Text = "Preset $name aplicado: Series $($d.console), $($d.res), $($up.ToUpper()) $($d.mode), texturas $($d.tex), limite $($d.fps) FPS, geração $mult. Vale ao clicar em JOGAR."
    } catch { $ui.Status.Text = "Não deu para aplicar o preset: $($_.Exception.Message)" }
}
foreach ($pair in @(@('GfxFraco','Fraco'), @('GfxEquilibrado','Equilibrado'), @('GfxForte','Forte'), @('GfxUltra','Ultra'))) {
    $btn = $win.FindName($pair[0]); $btn.Tag = $pair[1]
    $btn.Add_Click({ Apply-GraphicsPreset ([string]$this.Tag) })
}
# integridade do shader-replace (manifesto empacotado): pacote incompleto vira artefato/crash silencioso
function Test-ShaderReplace {
    $man = if ($gpu.Amd) { Join-Path $bin 'larp-amd\shader-replace-manifest.txt' } else { Join-Path $bin 'shader-replace-manifest.txt' }
    $dir = if ($gpu.Amd) { Join-Path $bin 'larp-amd\shader-replace' } else { Join-Path $bin 'shader-replace' }
    if (-not (Test-Path $man)) { return $true }
    $bad = 0; $n = 0
    foreach ($line in Get-Content $man) {
        if ($line -match '^([0-9A-Fa-f]{64})\s+(.+)$') {
            $n++; $f = Join-Path $dir $Matches[2].Trim()
            if (-not (Test-Path $f) -or (Get-FileHash $f).Hash -ne $Matches[1].ToUpper()) { $bad++ }
        }
    }
    if ($bad -gt 0) {
        [void][Windows.MessageBox]::Show("O pacote de shaders (shader-replace) está incompleto: $bad de $n arquivos faltando ou diferentes.`n`nIsso causa artefatos e crashes. Baixe o pacote completo da Release e copie por cima da pasta, mantendo data e cache. Não apague seu save.", 'Kauê Modz', 'OK', 'Error')
        return $false
    }
    return $true
}
# pos-crash em pt-BR: launch.ps1 grava logs\last-exit.txt; mostra uma vez por saida
try {
    $exitFile = Join-Path $here 'logs\last-exit.txt'
    if ((Test-Path $exitFile) -and -not $env:KAUEMODZ_LAUNCHER_SNAPSHOT) {
        $kv = @{}; foreach ($l in Get-Content $exitFile) { if ($l -match '^([^=]+)=(.*)$') { $kv[$Matches[1]] = $Matches[2] } }
        $code = 0; [void][int]::TryParse([string]$kv['exit'], [ref]$code)
        if ($code -ne 0 -and $state.lastCrashSeen -ne [string]$kv['when']) {
            $cause = switch ($code) {
                -2005270523 { 'A placa de vídeo foi removida/perdida pelo driver (device removed). Costuma ser VRAM cheia, perfil manual no NVIDIA Profile Inspector ou shader heap. Tente o preset Fraco/Equilibrado, feche overlays e atualize o driver.' }
                -1073741819 { 'Falha de acesso à memória (comum no compilador de shaders AMD ou em placa sem memória). Tente o preset Fraco, Series S e deixe a primeira compilação terminar sem fechar.' }
                -1073740791 { 'Faltou memória de vídeo ou a placa errada foi escolhida (notebook com vídeo integrado). Confira se o jogo abre na placa dedicada e use o preset Fraco.' }
                -2147483645 { 'Arquivo do jogo faltando ou ilegível. Confira a pasta do jogo escolhida e se o disco não encheu.' }
                -529697949 { 'Exceção do núcleo ao preparar shaders ou carregar recurso. Clique em Preparar shaders (continua de onde parou) e tente de novo; se repetir, mande logs\\play.log.' }
                default { 'Saída inesperada do núcleo. Veja o fim de logs\play.log: as últimas linhas dizem o motivo. Preset Fraco e fechar programas pesados ajuda na maioria dos PCs.' }
            }
            $state.lastCrashSeen = [string]$kv['when']; try { $state | ConvertTo-Json | Set-Content $stateFile -Encoding utf8 } catch {}
            [void][Windows.MessageBox]::Show("Da última vez o jogo fechou com erro (código $code).`n`n$cause`n`nLogs em: $(Join-Path $here 'logs')`nPara pedir ajuda, mande a pasta logs (sem seu save).", 'Kauê Modz — o que aconteceu', 'OK', 'Warning')
        }
    }
} catch {}


# v1.1 beta: Prepare Shaders do VODKA (Full) com progresso, sem abrir o jogo
$win.FindName('BtnPrepareShaders').Add_Click({
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de preparar os shaders.'; return }
    if ($gpu.Amd) { $ui.Status.Text = 'Preparar shaders antecipado é do núcleo NVIDIA (VODKA). No AMD a compilação acontece na primeira abertura.'; return }
    $gameDir = Get-GameDir; if (-not $gameDir) { Show-GameDir; return }
    $panel = $win.FindName('UpdateProgressPanel'); $bar = $win.FindName('UpdateProgress')
    $txt = $win.FindName('UpdateProgressText'); $pct = $win.FindName('UpdateProgressPct')
    $win.FindName('UpdateProgressTitle').Text = 'Preparando shaders'
    $win.FindName('UpdateProgressHint').Text = 'Pode levar vários minutos na primeira vez. Não feche o launcher; se interromper, continua de onde parou.'
    $panel.Visibility = 'Visible'; $bar.Value = 0; $pct.Text = '0%'; $txt.Text = 'Começando...'
    $log = Join-Path $here 'logs\prepare-shaders.log'
    New-Item -ItemType Directory -Force (Join-Path $here 'logs') | Out-Null
    $env:LARP_CACHE_DIR = Join-Path $here 'cache'; $env:LARP_DATA_DIR = Join-Path $here 'data'
    $proc = Start-Process (Join-Path $bin 'vodka.exe') -ArgumentList @('prepare-shaders', "`"$gameDir`"", '--pipelines') -WorkingDirectory $here -WindowStyle Hidden -PassThru -RedirectStandardOutput $log -RedirectStandardError "$log.err"
    $timer = New-Object Windows.Threading.DispatcherTimer; $timer.Interval = [TimeSpan]::FromMilliseconds(700)
    $timer.Add_Tick({
        try {
            $last = Get-Content $log -Tail 5 -ErrorAction SilentlyContinue | Where-Object { $_ -match 'PROGRESS (\d+)/(\d+)' } | Select-Object -Last 1
            if ($last -match 'PROGRESS (\d+)/(\d+)') {
                $done = [int]$Matches[1]; $total = [math]::Max(1, [int]$Matches[2]); $p = [int](100 * $done / $total)
                $bar.Value = $p; $pct.Text = "$p%"; $txt.Text = "Preparando shaders... $done de $total"
                $ui.Status.Text = $txt.Text
            }
        } catch {}
        if ($proc.HasExited) {
            $timer.Stop(); $panel.Visibility = 'Collapsed'
            if ($proc.ExitCode -eq 0) { $state.shader_notice_073 = $true; try { $state | ConvertTo-Json | Set-Content $stateFile -Encoding utf8 } catch {}; $ui.Status.Text = 'Shaders preparados. Agora é só clicar em JOGAR.' }
            else { $ui.Status.Text = "Preparar shaders terminou com erro ($($proc.ExitCode)). Veja logs\prepare-shaders.log; clicar de novo continua de onde parou." }
        }
    }.GetNewClosure())
    $timer.Start()
})

$ui.BtnPlay.Add_Click({
    try {
        if (Test-GameOpen) { $ui.Status.Text = 'O jogo já está aberto.'; return }
        $core = if ($gpu.Amd) { 'larp-amd\larp.exe' } else { 'vodka.exe' }   # ETAPA 80
        if (-not (Test-Path (Join-Path $bin $core))) {
            # ETAPA 26: codigo-fonte do GitHub no lugar do pacote da Release
            $url = $releasesUrl
            $msg = "Falta o bin\$core`: esta pasta é o código-fonte do Kauê Modz, não o pacote para jogar.`n`nBaixe o Kaue-Modz-vX.Y.zip em Assets, na página de Releases, e use a pasta dele.`n`nAbrir a página de download agora?"
            if ([Windows.MessageBox]::Show($msg, 'Kauê Modz', 'YesNo', 'Warning') -eq 'Yes') { Start-Process $url }
            return
        }
        if (-not (Get-GameDir)) { Show-GameDir; return }
        if ($gpuUnsupported) {
            $msg = "Sua placa ($($gpu.Name)) não é suportada: o Kauê Modz é para NVIDIA RTX e, em teste, AMD, e o jogo deve fechar sozinho.`n`nTentar abrir assim mesmo?"
            if ([Windows.MessageBox]::Show($msg, 'Kauê Modz', 'YesNo', 'Warning', 'No') -ne 'Yes') { return }
        }
        $mode = Get-Mode; $mult = Get-Mult; $fgOn = -not $ui.FgOff.IsChecked
        # ETAPA 27: o DLSS Frame Generation (MFG Super Motion e o nativo) exige o Agendamento de GPU do Windows
        if ($fgOn -and $mode -in 'dlss', 'native') {
            # ETAPA 32: estado real pelo driver; o registro sozinho dava falso "desligado"
            $hags = Get-HagsState
            if ($hags -eq 'off') {
                $msg = "O ""Agendamento de GPU acelerado por hardware"" está desligado no Windows.`n`nSem ele a NVIDIA não liga o DLSS Frame Generation, e o MFG Super Motion não carrega.`n`nPara ligar: Configurações > Sistema > Vídeo > Gráficos, ative a opção e reinicie o PC.`n`nSim: abrir essas configurações agora.`nNão: jogar assim mesmo."
                if ([Windows.MessageBox]::Show($msg, 'Kauê Modz', 'YesNo', 'Warning') -eq 'Yes') {
                    Start-Process 'ms-settings:display-advancedgraphics'
                    return
                }
            } elseif ($hags -eq 'reboot') {
                $msg = "O ""Agendamento de GPU acelerado por hardware"" está ligado nas configurações, mas o Windows só aplica depois de reiniciar o PC.`n`nAté reiniciar, a NVIDIA não liga o DLSS Frame Generation, e o MFG Super Motion não carrega.`n`nSim: jogar assim mesmo.`nNão: voltar (reinicie o PC e abra de novo)."
                if ([Windows.MessageBox]::Show($msg, 'Kauê Modz', 'YesNo', 'Warning') -ne 'Yes') { return }
            }
        }
        $preset = if ($ui.PresetA.IsChecked) { 'A' } else { 'C' }
        $console = if ($ui.ConX.IsChecked) { 'X' } else { 'S' }

        try {
            $drive = [IO.DriveInfo]::new([IO.Path]::GetPathRoot($here))
            if ($drive.AvailableFreeSpace -lt 10GB) {
                if ([Windows.MessageBox]::Show("Só restam $([math]::Round($drive.AvailableFreeSpace/1GB,1)) GB livres no disco do Kauê Modz.`n`nCache de shaders e saves precisam de espaço: com o disco cheio o jogo crasha compilando. Liberar espaço antes é o recomendado.`n`nJogar mesmo assim?", 'Kauê Modz', 'YesNo', 'Warning', 'No') -ne 'Yes') { return }
            }
        } catch {}
        if (-not (Test-ShaderReplace)) { return }
        # v1.1 beta: primeira abertura da beta recompila shaders uma vez (formato novo do VODKA 0.7.3)
        if (-not $state.shader_notice_073) {
            [void][Windows.MessageBox]::Show("Primeira abertura da v1.1 beta: os shaders recompilam UMA vez (núcleo novo).`n`nPode levar de 10 a 30 minutos (mais em PC fraco), com engasgos e o controle respondendo só no fim. NÃO feche o jogo no meio e não apague a pasta cache: depois dessa vez abre rápido.", 'Kauê Modz v1.1 beta', 'OK', 'Information')
            $state.shader_notice_073 = $true; try { $state | ConvertTo-Json | Set-Content $stateFile -Encoding utf8 } catch {}
        }
        # v1.1 beta: geracao de quadros exige upscaler explicito (default/off = FG liga sem gerar)
        if ($fgOn) {
            $curUp = $null
            try { $curUp = (Read-IniValues $settingsIni)['picture|upscaler'] } catch {}
            if (-not $curUp -or $curUp -in 'default','off','xess') {
                Set-IniKey $settingsIni 'picture' 'upscaler' $(if ($gpu.Amd -or $gpu.Gtx) { 'fsr' } else { 'dlss' })
            }
        }
        $generator = if ($mode -eq 'native') { 'dlss' } else { $mode }
        Set-IniValue $settingsIni 'frame_generator' $generator ' = '
        Set-IniValue $settingsIni 'frame_generation' $(if ($fgOn) { $mult } else { 'off' }) ' = '
        if ($mode -eq 'dlss') { Set-IniValue $sm86Ini 'Preset' $preset '=' }
        $state.controlScheme = Get-ControlScheme; $state.console = $console; $state.mode = $mode; $state.mult = $mult; $state.preset = $preset; $state.fg = $(if ($fgOn) { 'on' } else { 'off' })   # ETAPA 66: guarda junto o guide_seen
        $state | ConvertTo-Json | Set-Content $stateFile -Encoding utf8

        $args_ = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$(Join-Path $bin 'launch.ps1')`"")
        if ($console -eq 'S') { $args_ += '-SeriesS' }
        $args_ += switch ($mode) { 'dlss' { '-Sm86' } 'native' { '-NativeFg' } default { '-Mvfg' } }
        if ($gpu.Amd) { $args_ += '-Larp' }
        Start-Process powershell -ArgumentList $args_ -WorkingDirectory $here -WindowStyle Minimized
        $win.Close()
    } catch { $ui.Status.Text = "Erro: $($_.Exception.Message)" }
})

$ui.BtnRestore.Add_Click({
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de restaurar.'; return }
    $p = Join-Path $here 'padrao-stivenlarp'
    try {
        # v1.1 beta: valida as fontes antes e so copia o que existe (o repo nao traz vodka.exe no padrao;
        # antes a falha no meio deixava estado misto). Backup do settings atual primeiro.
        $jobs = @(
            @((Join-Path $p 'settings.ini'), $settingsIni),
            @((Join-Path $p 'launch.ps1'), (Join-Path $bin 'launch.ps1')),
            @((Join-Path $p 'options.ini'), (Join-Path $here 'options.ini')),
            @((Join-Path $p 'menu_style.ini'), (Join-Path (Split-Path $settingsIni) 'menu_style.ini'))
        ) | Where-Object { Test-Path $_[0] }
        if ($jobs.Count -eq 0) { throw 'pasta padrao-stivenlarp vazia ou faltando' }
        if (Test-Path $settingsIni) { Copy-Item $settingsIni "$settingsIni.bak-pre-restore" -Force -ErrorAction SilentlyContinue }
        foreach ($j in $jobs) { Copy-Item $j[0] $j[1] -Force -ErrorAction Stop }
        $ui.PresetA.IsChecked = $true
        $ui.Status.Text = "Padrão do Kauê Modz restaurado ($($jobs.Count) arquivos; settings anterior em settings.ini.bak-pre-restore)."
    } catch { $ui.Status.Text = "Erro ao restaurar: $($_.Exception.Message)" }
})

$ui.BtnFolder.Add_Click({ Start-Process explorer.exe $here })

# --- ETAPA 70: saves. O jogo guarda em data\7952987A\saves\<usuario>\<perfil>\ (SARCnnnn = jogos salvos).
$saveRoot = Join-Path $here 'data\7952987A\saves'
function Get-SaveProfiles([string]$root) {
    # perfis = pastas que tem SARC* ou Player* dentro (o perfil do jogo, ex.: 00000000-...-00007952987a)
    if (-not (Test-Path $root)) { return @() }
    # a propria pasta conta: a confirmacao da importacao recebe o perfil direto (antes dizia "0 jogos salvos")
    @(@(Get-Item -LiteralPath $root -Force) + @(Get-ChildItem $root -Directory -Recurse -Depth 6 -ErrorAction SilentlyContinue) | Where-Object {
        @(Get-ChildItem $_.FullName -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -like 'SARC*' -or $_.Name -like 'Player~*' }).Count -gt 0 })
}
function Get-SaveSummary([string]$root) {
    $p = @(Get-SaveProfiles $root)
    if ($p.Count -eq 0) { return @{ Count = 0; Last = $null } }
    $slots = @($p | ForEach-Object { Get-ChildItem $_.FullName -Directory -Filter 'SARC*' -ErrorAction SilentlyContinue })
    $last = $slots | ForEach-Object { Get-ChildItem $_.FullName -Recurse -File -ErrorAction SilentlyContinue } | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    @{ Count = $slots.Count; Last = $(if ($last) { $last.LastWriteTime } else { $null }) }
}
function Show-Saves {
    $s = Get-SaveSummary $saveRoot
    $win.FindName('SaveText').Text = $(if ($s.Count -eq 0) { 'Nenhum jogo salvo ainda.' }
        else { '{0} jogo(s) salvo(s), o último em {1:dd/MM/yyyy HH:mm}.' -f $s.Count, $s.Last })
}
function Find-SaveSource([string]$pick) {
    # aceita a pasta da outra instalacao, a data, a 7952987A, a saves ou o proprio perfil
    $cand = @(Get-SaveProfiles $pick)
    $mine = (Resolve-Path $saveRoot -ErrorAction SilentlyContinue).Path
    $cand = @($cand | Where-Object { -not ($mine -and $_.FullName.StartsWith($mine, [StringComparison]::OrdinalIgnoreCase)) } | Where-Object { $_.FullName -notmatch '\\saves-backup' })
    $cand | Sort-Object { (Get-ChildItem $_.FullName -Recurse -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1).LastWriteTime } -Descending | Select-Object -First 1
}
function Find-KnownSaves {
    # ETAPA 76: onde o Larp, o LarpCity e o VODKA guardam o save em %LOCALAPPDATA% (os mesmos lugares que o VODKA
    # procura): larp\data e as pastas dos launchers, ate dois niveis abaixo. Do mais novo para o mais antigo.
    $dirs = @((Join-Path $env:LOCALAPPDATA 'larp\data'), (Join-Path $env:APPDATA 'app.skuza.vodka\data'))   # v1.1 beta: VODKA GUI guarda no Roaming
    foreach ($d in @(Get-ChildItem $env:LOCALAPPDATA -Directory -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -match 'larp|americas|gta|vodka' })) {
        $dirs += Join-Path $d.FullName 'data'
        foreach ($s in @(Get-ChildItem $d.FullName -Directory -Force -ErrorAction SilentlyContinue)) {
            $dirs += Join-Path $s.FullName 'data'
            foreach ($q in @(Get-ChildItem $s.FullName -Directory -Force -ErrorAction SilentlyContinue)) { $dirs += Join-Path $q.FullName 'data' }
        }
    }
    $found = @()
    foreach ($d in @($dirs | Sort-Object -Unique)) {
        $saves = Join-Path $d '7952987A\saves'
        if (-not (Test-Path -LiteralPath $saves)) { continue }
        $p = Find-SaveSource $saves
        if (-not $p) { continue }
        $s = Get-SaveSummary $p.Parent.FullName
        if ($s.Count -gt 0) { $found += [pscustomobject]@{ Dir = $p; Count = $s.Count; Last = $s.Last } }
    }
    @($found | Sort-Object Last -Descending)
}

# v1.1 beta: troca de save de verdade. Cada container guarda o conteudo numa subpasta vNN e o jogo le a
# MAIOR versao: copiar por cima (merge) deixava a vNN antiga vencendo o preset/importado. Aqui: valida a
# origem, RENOMEIA a raiz saves inteira para backup (arvore exata, sem aninhar), cria destino vazio,
# copia, verifica 1 vNN por container + hashes, e restaura o backup se qualquer passo falhar.
function Get-SaveTreeInfo([string]$root) {
    $files = @(Get-ChildItem $root -Recurse -File -ErrorAction SilentlyContinue)
    $containers = @(Get-ChildItem $root -Directory -Recurse -Depth 6 -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^(SARC\d+|Player|SettingsProfileSettings)~' })
    $bad = @($containers | Where-Object { @(Get-ChildItem $_.FullName -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^v\d+$' }).Count -ne 1 })
    @{ Files = $files; Containers = $containers; Bad = $bad }
}
function Install-SaveTree([string]$srcSaves, [string]$saveRoot, [string]$here) {
    # $srcSaves = pasta 'saves' da origem (contem <usuario>\<perfil>\containers)
    $info = Get-SaveTreeInfo $srcSaves
    if ($info.Containers.Count -eq 0 -or $info.Files.Count -eq 0) { throw 'origem sem containers de save reconhecidos (SARC/Player)' }
    if ($info.Bad.Count -gt 0) { throw "origem inconsistente: container sem exatamente uma pasta vNN ($($info.Bad[0].Name))" }
    $hashes = @{}
    foreach ($f in $info.Files) { $hashes[$f.FullName.Substring($srcSaves.Length).TrimStart('\')] = (Get-FileHash $f.FullName).Hash }
    $backup = $null
    if (Test-Path $saveRoot) {
        $backup = Join-Path $here ('data\7952987A\saves-backup\' + (Get-Date -Format 'yyyy-MM-dd_HH-mm-ss'))
        New-Item -ItemType Directory -Force (Split-Path $backup) | Out-Null
        if (Test-Path $backup) { $backup = "$backup-$([guid]::NewGuid().ToString('N').Substring(0,6))" }
        Move-Item -LiteralPath $saveRoot -Destination $backup -ErrorAction Stop
    }
    try {
        New-Item -ItemType Directory -Force $saveRoot | Out-Null
        foreach ($f in $info.Files) {
            $rel = $f.FullName.Substring($srcSaves.Length).TrimStart('\')
            $destFile = Join-Path $saveRoot $rel
            New-Item -ItemType Directory -Force (Split-Path $destFile) | Out-Null
            Copy-Item $f.FullName $destFile -Force -ErrorAction Stop
        }
        $after = Get-SaveTreeInfo $saveRoot
        if ($after.Containers.Count -ne $info.Containers.Count) { throw "verificacao falhou: $($after.Containers.Count) containers instalados, esperado $($info.Containers.Count)" }
        if ($after.Bad.Count -gt 0) { throw "verificacao falhou: container com vNN duplicada ($($after.Bad[0].Name))" }
        foreach ($rel in $hashes.Keys) {
            $destFile = Join-Path $saveRoot $rel
            if (-not (Test-Path $destFile) -or (Get-FileHash $destFile).Hash -ne $hashes[$rel]) { throw "verificacao falhou: hash diferente em $rel" }
        }
    } catch {
        # restaura o save anterior exatamente como estava
        try {
            if (Test-Path $saveRoot) { Remove-Item $saveRoot -Recurse -Force -ErrorAction Stop }
            if ($backup -and (Test-Path $backup)) { Move-Item -LiteralPath $backup -Destination $saveRoot -ErrorAction Stop }
        } catch { throw "$($_.Exception.Message) (e a restauracao do backup falhou: $($_.Exception.Message); backup em $backup)" }
        throw
    }
    return $backup
}

function Import-Save {
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de importar o save.'; return }
    $src = $null
    $known = @(Find-KnownSaves)
    for ($i = 0; $i -lt $known.Count; $i++) {
        $k = $known[$i]
        $no = if ($i + 1 -lt $known.Count) { 'ver o próximo que achei' } else { 'escolher outra pasta' }
        $msg = "Achei um save do Larp/VODKA ({0} de {1}) em:`n{2}`n`n{3} jogo(s) salvo(s), o último em {4:dd/MM/yyyy HH:mm}.`n`nImportar este? (Não = {5})" -f ($i + 1), $known.Count, $k.Dir.FullName, $k.Count, $k.Last, $no
        $a = [Windows.MessageBox]::Show($msg, 'Kauê Modz', 'YesNoCancel', 'Question')
        if ($a -eq 'Cancel') { return }
        if ($a -eq 'Yes') { $src = $k.Dir; break }
    }
    if (-not $src) {
        Add-Type -AssemblyName System.Windows.Forms
        $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
        $dlg.Description = 'Escolha a pasta da outra instalação (Kauê Modz, StivenLarp, Larp ou VODKA) ou a pasta saves dela'
        $dlg.ShowNewFolderButton = $false
        if ($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }
        $src = Find-SaveSource $dlg.SelectedPath
        if (-not $src) { [void][Windows.MessageBox]::Show("Não achei nenhum save em:`n$($dlg.SelectedPath)`n`nEscolha a pasta da outra instalação: a que tem data\7952987A\saves.", 'Kauê Modz', 'OK', 'Warning'); return }
    }
    $s = Get-SaveSummary $src.FullName
    $msg = "Importar o save de:`n$($src.FullName)`n`n{0} jogo(s) salvo(s), o último em {1:dd/MM/yyyy HH:mm}.`n`nDestino (esta instalação):`n$saveRoot`n`nO save atual inteiro vira backup em data\7952987A\saves-backup (renomeado, sem misturar) e o importado entra no lugar dele, com verificação." -f $s.Count, $s.Last
    if ([Windows.MessageBox]::Show($msg, 'Kauê Modz', 'YesNo', 'Question') -ne 'Yes') { return }
    try {
        # origem no formato saves\<usuario>\<perfil>: monta uma arvore saves temporaria so com esse perfil
        $stage = Join-Path $env:TEMP ('kaue-modz-import-' + [guid]::NewGuid().ToString('N'))
        $relProfile = (Split-Path (Split-Path $src.FullName -Parent) -Leaf) + '\' + $src.Name
        $stageProfile = Join-Path $stage $relProfile
        New-Item -ItemType Directory -Force $stageProfile | Out-Null
        Copy-Item (Join-Path $src.FullName '*') $stageProfile -Recurse -Force -ErrorAction Stop
        try { $bk = Install-SaveTree $stage $saveRoot $here } finally { Remove-Item $stage -Recurse -Force -ErrorAction SilentlyContinue }
        Show-Saves; $ui.Status.Text = "Save importado e verificado. O anterior ficou em $bk."
    } catch { [void][Windows.MessageBox]::Show("Não deu para importar: $($_.Exception.Message)`nSeu save anterior foi restaurado (backup em data\7952987A\saves-backup).", 'Kauê Modz', 'OK', 'Error') }
}
$win.FindName('BtnSaveOpen').Add_Click({
    New-Item -ItemType Directory -Force $saveRoot | Out-Null
    $p = @(Get-SaveProfiles $saveRoot) | Select-Object -First 1
    Start-Process explorer.exe $(if ($p) { $p.FullName } else { $saveRoot })
})
$win.FindName('BtnSaveImport').Add_Click({ Import-Save })
Show-Saves

# --- presets de save v1.1.1 (igual Americas Launcher: baixa o preset e instala no lugar certo) ---
$savePresets = @('%100 Story','%20 Story','%50 Story','%70 Story','Chapter 1 - Jason House','Chapter 1 - Missions 1-19','Chapter 2 - Can control both characters','Chapter 2 - Missions 1-10','Chapter 3 - Missions 1-5','Chapter 3 - Start','Modded Starter - Maxed Everything!!!!')
$presetBox = $win.FindName('SavePresetBox')
foreach ($pn in $savePresets) { [void]$presetBox.Items.Add($pn) }
$presetBox.SelectedIndex = 4
$win.FindName('BtnSavePreset').Add_Click({
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de instalar o preset.'; return }
    $name = [string]$presetBox.SelectedItem
    if (-not $name) { return }
    if ([Windows.MessageBox]::Show("Instalar o preset '$name'?`n`nDestino (esta instalação):`n$saveRoot`n`nSeu save atual inteiro vira backup em data\7952987A\saves-backup (renomeado, sem misturar com o preset) e o preset entra no lugar dele, com verificação por hash. Se falhar, o save anterior volta sozinho.", 'Kauê Modz', 'YesNo', 'Question') -ne 'Yes') { return }
    # barra de progresso igual a da atualizacao: download/instalacao em outra thread, janela nao trava
    $panel = $win.FindName('UpdateProgressPanel'); $bar = $win.FindName('UpdateProgress')
    $txt = $win.FindName('UpdateProgressText'); $pct = $win.FindName('UpdateProgressPct')
    $win.FindName('UpdateProgressTitle').Text = 'Instalando preset de save'
    $win.FindName('UpdateProgressHint').Text = 'Pode deixar aberto: o launcher continua respondendo até finalizar a instalação.'
    $panel.Visibility = 'Visible'; $bar.Value = 0; $pct.Text = '0%'; $txt.Text = "Preparando o preset $name..."
    $ui.Status.Text = "Instalando preset $name..."
    $presetState = [hashtable]::Synchronized(@{ pct = 2; msg = "Preparando o preset $name..."; done = $false; error = ''; backup = '' })
    $presetPs = [powershell]::Create()
    [void]$presetPs.AddScript({
        param($state, $name, $here, $saveRoot)
        try {
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
            $url = 'https://raw.githubusercontent.com/isaac-btw/AmericasLauncher/main/saves/' + [Uri]::EscapeDataString("$name.zip")
            $tmp = Join-Path $env:TEMP ('kaue-modz-preset-' + [guid]::NewGuid().ToString('N'))
            New-Item -ItemType Directory -Force $tmp | Out-Null
            $zip = Join-Path $tmp 'preset.zip'
            $state.msg = "Baixando preset $name..."
            $req = [Net.HttpWebRequest]::Create($url); $req.UserAgent = 'Kaue-Modz-Launcher'; $req.Timeout = 900000
            $resp = $req.GetResponse(); $total = $resp.ContentLength
            $in = $resp.GetResponseStream(); $out = [IO.File]::Create($zip)
            $buf = New-Object byte[] 262144; $got = [int64]0
            try {
                while (($n = $in.Read($buf, 0, $buf.Length)) -gt 0) {
                    $out.Write($buf, 0, $n); $got += $n
                    if ($total -gt 0) {
                        $state.pct = [int](5 + (65 * $got / $total))
                        $state.msg = ("Baixando preset {0}... {1:N1} de {2:N1} MB" -f $name, ($got/1MB), ($total/1MB))
                    }
                }
            } finally { $out.Close(); $in.Close(); $resp.Close() }
            $state.pct = 74; $state.msg = 'Extraindo o preset...'
            Expand-Archive $zip -DestinationPath $tmp -Force
            $srcSaves = Join-Path $tmp 'saves'
            if (-not (Test-Path $srcSaves)) { $srcSaves = (Get-ChildItem $tmp -Directory -Recurse | Where-Object { $_.Name -eq 'saves' } | Select-Object -First 1).FullName }
            if (-not $srcSaves -or -not (Get-ChildItem $srcSaves -Recurse -File -ErrorAction SilentlyContinue)) { throw 'preset sem save reconhecido' }
            # v1.1 beta (causa-raiz do bug): o preset SUBSTITUI a raiz saves. Copiar por cima deixava a
            # pasta vNN antiga (maior) vencendo a do preset e o jogo voltava ao save anterior/prologo.
            $containers = @(Get-ChildItem $srcSaves -Directory -Recurse -Depth 6 -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^(SARC\d+|Player|SettingsProfileSettings)~' })
            if ($containers.Count -eq 0) { throw 'preset sem containers de save reconhecidos (SARC/Player)' }
            foreach ($c in $containers) {
                if (@(Get-ChildItem $c.FullName -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^v\d+$' }).Count -ne 1) { throw "preset inconsistente: container $($c.Name) sem exatamente uma pasta vNN" }
            }
            $files = @(Get-ChildItem $srcSaves -Recurse -File)
            $hashes = @{}
            foreach ($f in $files) { $hashes[$f.FullName.Substring($srcSaves.Length).TrimStart('\')] = (Get-FileHash $f.FullName).Hash }
            $state.pct = 82; $state.msg = 'Guardando seu save atual (backup renomeado, sem misturar)...'
            $backup = $null
            if (Test-Path $saveRoot) {
                $backup = Join-Path $here ('data\7952987A\saves-backup\' + (Get-Date -Format 'yyyy-MM-dd_HH-mm-ss'))
                New-Item -ItemType Directory -Force (Split-Path $backup) | Out-Null
                if (Test-Path $backup) { $backup = "$backup-$([guid]::NewGuid().ToString('N').Substring(0,6))" }
                Move-Item -LiteralPath $saveRoot -Destination $backup -ErrorAction Stop
            }
            try {
                $state.pct = 90; $state.msg = 'Instalando o preset no destino vazio...'
                New-Item -ItemType Directory -Force $saveRoot | Out-Null
                $doneFiles = 0
                foreach ($f in $files) {
                    $rel = $f.FullName.Substring($srcSaves.Length).TrimStart('\')
                    $destFile = Join-Path $saveRoot $rel
                    New-Item -ItemType Directory -Force (Split-Path $destFile) | Out-Null
                    Copy-Item $f.FullName $destFile -Force -ErrorAction Stop
                    $doneFiles++
                    if ($files.Count -gt 0) { $state.pct = [int](90 + (8 * $doneFiles / $files.Count)); $state.msg = "Instalando o preset... arquivo $doneFiles de $($files.Count)" }
                }
                $state.pct = 99; $state.msg = 'Verificando o preset instalado (containers, vNN e hashes)...'
                $after = @(Get-ChildItem $saveRoot -Directory -Recurse -Depth 6 -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^(SARC\d+|Player|SettingsProfileSettings)~' })
                if ($after.Count -ne $containers.Count) { throw "verificacao falhou: $($after.Count) containers instalados, esperado $($containers.Count)" }
                foreach ($c in $after) {
                    if (@(Get-ChildItem $c.FullName -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^v\d+$' }).Count -ne 1) { throw "verificacao falhou: vNN duplicada em $($c.Name)" }
                }
                foreach ($rel in $hashes.Keys) {
                    $destFile = Join-Path $saveRoot $rel
                    if (-not (Test-Path $destFile) -or (Get-FileHash $destFile).Hash -ne $hashes[$rel]) { throw "verificacao falhou: hash diferente em $rel" }
                }
                $state.backup = [string]$backup
            } catch {
                $fail = $_.Exception.Message
                try {
                    if (Test-Path $saveRoot) { Remove-Item $saveRoot -Recurse -Force -ErrorAction Stop }
                    if ($backup -and (Test-Path $backup)) { Move-Item -LiteralPath $backup -Destination $saveRoot -ErrorAction Stop }
                } catch { throw "$fail (restauracao do backup falhou: $($_.Exception.Message); backup em $backup)" }
                throw "$fail Seu save anterior foi restaurado."
            }
            Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
            $state.pct = 100; $state.msg = 'Preset instalado.'
        } catch { $state.error = $_.Exception.Message }
        $state.done = $true
    }).AddArgument($presetState).AddArgument($name).AddArgument($here).AddArgument($saveRoot)
    $presetAsync = $presetPs.BeginInvoke()
    $presetTimer = New-Object Windows.Threading.DispatcherTimer
    $presetTimer.Interval = [TimeSpan]::FromMilliseconds(120)
    $presetTimer.Add_Tick({
        $bar.Value = [double]$presetState.pct; $pct.Text = "$([int]$presetState.pct)%"; $txt.Text = [string]$presetState.msg
        $ui.Status.Text = [string]$presetState.msg
        if (-not $presetState.done) { return }
        $presetTimer.Stop(); try { $presetPs.EndInvoke($presetAsync) } catch {}; $presetPs.Dispose()
        $panel.Visibility = 'Collapsed'
        if ($presetState.error) {
            $ui.Status.Text = 'Não deu para instalar o preset.'
            [void][Windows.MessageBox]::Show("Não deu para instalar o preset:`n$($presetState.error)`nSeu save anterior está em data\7952987A\saves-backup.", 'Kauê Modz', 'OK', 'Error')
            return
        }
        Show-Saves; $ui.Status.Text = "Preset '$name' instalado e verificado em $saveRoot. O save anterior ficou em $($presetState.backup)."
    }.GetNewClosure())
    $presetTimer.Start()
})

# --- versao e aviso de versao nova (ETAPA 28) ---
$win.FindName('VerRun').Text = $appVersionLabel
function Test-Newer([string]$tag) { try { $num = { param($s) [version](($s.Trim().TrimStart('v','V')) -replace '-.*$','') }; (& $num $tag) -gt (& $num $appVersion) } catch { $false } }   # beta: compara so o numero; prerelease nao entra no aviso automatico
$script:updateTag = $null
function Show-Update([string]$tag) {
    $script:updateTag = $tag
    $ui.UpdateBox.Tag = "Nova versão $tag disponível!"
    $ui.UpdateBox.Visibility = 'Visible'
}
function Test-GameOpenForUpdate {
    [bool](Get-Process vodka, larp, game_scarlett_master -ErrorAction SilentlyContinue)
}
function Invoke-AutoUpdate {
    if (Test-GameOpenForUpdate) {
        [void][Windows.MessageBox]::Show("O jogo está aberto. Feche o jogo para atualizar o Kauê Modz: a atualização troca arquivos do launcher e dos núcleos, e isso não pode ser feito com o jogo rodando.", 'Kauê Modz', 'OK', 'Warning')
        return
    }
    $answer = [Windows.MessageBox]::Show("Baixar e instalar a atualização $($script:updateTag) agora?`n`nSeus saves, configurações e a pasta do jogo escolhida são mantidos. O launcher fecha e abre de novo sozinho no final.", 'Kauê Modz', 'YesNo', 'Question')
    if ($answer -ne 'Yes') { return }
    $ui.UpdateBox.IsEnabled = $false
    $panel = $win.FindName('UpdateProgressPanel'); $bar = $win.FindName('UpdateProgress')
    $txt = $win.FindName('UpdateProgressText'); $pct = $win.FindName('UpdateProgressPct')
    $win.FindName('UpdateProgressTitle').Text = 'Atualizando o Kauê Modz'; $win.FindName('UpdateProgressHint').Text = 'Pode deixar aberto: o launcher continua respondendo e reabre sozinho no final.'
    $panel.Visibility = 'Visible'; $bar.Value = 0; $pct.Text = '0%'; $txt.Text = 'Procurando a atualização no GitHub...'
    $ui.Status.Text = 'Atualizando...'
    # Download + extracao rodam em outra thread (runspace): a janela nao trava e a barra anda de verdade.
    $state = [hashtable]::Synchronized(@{ pct = 2; msg = 'Procurando a atualização no GitHub...'; done = $false; error = ''; tmpRoot = ''; srcRoot = ''; exePath = '' })
    $ps = [powershell]::Create()
    [void]$ps.AddScript({
        param($state, $updateApiUrl, $here, $bin)
        try {
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
            $rel = Invoke-RestMethod $updateApiUrl -Headers @{ 'User-Agent' = 'Kaue-Modz-Launcher' } -TimeoutSec 20
            $asset = $rel.assets | Where-Object { $_.name -like 'Kaue-Modz-update-*.zip' } | Select-Object -First 1
            if (-not $asset) { $asset = $rel.assets | Where-Object { $_.name -like 'Kaue-Modz-v*.zip' } | Select-Object -First 1 }
            if (-not $asset) { throw 'Nenhum pacote de atualização encontrado na Release.' }
            $tmpRoot = Join-Path $env:TEMP ('kaue-modz-update-' + [Guid]::NewGuid().ToString('N'))
            New-Item -ItemType Directory -Force $tmpRoot | Out-Null
            $zip = Join-Path $tmpRoot $asset.name
            $state.tmpRoot = $tmpRoot
            $state.msg = "Baixando $($asset.name)..."
            $req = [Net.HttpWebRequest]::Create($asset.browser_download_url)
            $req.UserAgent = 'Kaue-Modz-Launcher'; $req.Timeout = 900000
            $resp = $req.GetResponse(); $total = $resp.ContentLength
            if ($asset.size) { $total = [int64]$asset.size }
            $in = $resp.GetResponseStream(); $out = [IO.File]::Create($zip)
            $buf = New-Object byte[] 262144; $got = [int64]0
            try {
                while (($n = $in.Read($buf, 0, $buf.Length)) -gt 0) {
                    $out.Write($buf, 0, $n); $got += $n
                    if ($total -gt 0) {
                        $state.pct = [int](5 + (80 * $got / $total))
                        $state.msg = ("Baixando {0}... {1:N1} de {2:N1} MB" -f $asset.name, ($got/1MB), ($total/1MB))
                    }
                }
            } finally { $out.Close(); $in.Close(); $resp.Close() }
            if ($asset.size -and (Get-Item $zip).Length -ne [int64]$asset.size) { throw 'O download veio incompleto. Tente de novo.' }
            $state.pct = 88; $state.msg = 'Extraindo a atualização...'
            $stage = Join-Path $tmpRoot 'stage'
            Expand-Archive -Path $zip -DestinationPath $stage -Force
            $state.pct = 94; $state.msg = 'Conferindo o pacote...'
            $found = Get-ChildItem $stage -Recurse -Filter 'launcher.ps1' | Where-Object { $_.Directory.Name -eq 'bin' } | Select-Object -First 1
            if (-not $found) { throw 'Pacote de atualização inválido: não achei bin\launcher.ps1.' }
            $state.srcRoot = $found.Directory.Parent.FullName
            $updaterSrc = Join-Path $bin 'updater.ps1'
            if (-not (Test-Path $updaterSrc)) { $updaterSrc = Join-Path $state.srcRoot 'bin\updater.ps1' }
            Copy-Item $updaterSrc (Join-Path $tmpRoot 'updater.ps1') -Force
            $launcherExe = Get-ChildItem $here -Filter '*Launcher.exe' | Select-Object -First 1
            $state.exePath = if ($launcherExe) { $launcherExe.FullName } else { '' }
            $state.pct = 97; $state.msg = 'Instalando... o launcher vai fechar e abrir de novo.'
        } catch { $state.error = $_.Exception.Message }
        $state.done = $true
    }).AddArgument($state).AddArgument($updateApiUrl).AddArgument($here).AddArgument($bin)
    $async = $ps.BeginInvoke()
    $timer = New-Object Windows.Threading.DispatcherTimer
    $timer.Interval = [TimeSpan]::FromMilliseconds(120)
    $timer.Add_Tick({
        $bar.Value = [double]$state.pct; $pct.Text = "$([int]$state.pct)%"; $txt.Text = [string]$state.msg
        $ui.Status.Text = [string]$state.msg
        if (-not $state.done) { return }
        $timer.Stop(); try { $ps.EndInvoke($async) } catch {}; $ps.Dispose()
        if ($state.error) {
            $panel.Visibility = 'Collapsed'; $ui.UpdateBox.IsEnabled = $true
            $ui.Status.Text = 'Não deu para atualizar automaticamente.'
            [void][Windows.MessageBox]::Show("Não deu para atualizar automaticamente:`n$($state.error)`n`nVocê também pode baixar na página de Releases:`n$releasesUrl", 'Kauê Modz', 'OK', 'Error')
            return
        }
        $bar.Value = 100; $pct.Text = '100%'; $txt.Text = 'Instalando... o launcher vai fechar e abrir de novo.'
        $updaterTmp = Join-Path $state.tmpRoot 'updater.ps1'
        $args_ = @('-STA','-NoProfile','-ExecutionPolicy','Bypass','-WindowStyle','Hidden','-File',"`"$updaterTmp`"",
                   '-Source',"`"$($state.srcRoot)`"",'-Dest',"`"$here`"",'-LauncherExe',"`"$($state.exePath)`"",'-WaitPid',"$PID")
        Start-Process powershell.exe -ArgumentList $args_ -WindowStyle Hidden
        $win.Close()
    }.GetNewClosure())
    $timer.Start()
}
$ui.UpdateBox.Add_Click({ Invoke-AutoUpdate })
if ($env:KAUEMODZ_LAUNCHER_FAKE_LATEST) {
    # so para teste: finge que esta e a ultima versao no GitHub
    if (Test-Newer $env:KAUEMODZ_LAUNCHER_FAKE_LATEST) { Show-Update $env:KAUEMODZ_LAUNCHER_FAKE_LATEST }
} elseif (-not $env:KAUEMODZ_LAUNCHER_SNAPSHOT) {
    # pergunta ao GitHub a ultima Release sem travar a janela; sem internet, nao mostra nada
    $updPs = [powershell]::Create().AddScript({
        try {
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
            (Invoke-RestMethod 'https://api.github.com/repos/kaueyago/Kaue-Modz/releases/latest' `
                -Headers @{ 'User-Agent' = 'Kaue-Modz-Launcher' } -TimeoutSec 8).tag_name
        } catch { $null }
    })
    $updAsync = $updPs.BeginInvoke()
    $updTimer = New-Object Windows.Threading.DispatcherTimer
    $updTimer.Interval = [TimeSpan]::FromMilliseconds(400)
    $updTimer.Add_Tick({
        if (-not $updAsync.IsCompleted) { return }
        $updTimer.Stop()
        try { $tag = @($updPs.EndInvoke($updAsync))[0]; if ($tag -and (Test-Newer "$tag")) { Show-Update "$tag" } } catch {}
        $updPs.Dispose()
    })
    $updTimer.Start()
}


if ($env:KAUEMODZ_LAUNCHER_PAGE -eq 'graphics') { $win.FindName('NavGraphics').IsChecked = $true }   # so para conferir o visual
if ($env:KAUEMODZ_LAUNCHER_SNAPSHOT) {
    # so para conferir o visual: desenha a janela num PNG e sai, sem abrir nada
    if ($env:KAUEMODZ_LAUNCHER_SNAPSHOT_PROGRESS) { $win.FindName('UpdateProgressPanel').Visibility='Visible'; $win.FindName('UpdateProgress').Value=42; $win.FindName('UpdateProgressPct').Text='42%'; $win.FindName('UpdateProgressText').Text='Baixando Kaue-Modz-update-v1.1.2.zip... 5,9 de 13,9 MB' }
    $win.Show(); $win.UpdateLayout()
    $rtb = New-Object Windows.Media.Imaging.RenderTargetBitmap ([int]$win.ActualWidth), ([int]$win.ActualHeight), 96, 96, ([Windows.Media.PixelFormats]::Pbgra32)
    $rtb.Render($win)
    $enc = New-Object Windows.Media.Imaging.PngBitmapEncoder
    $enc.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($rtb))
    $fs = [IO.File]::Create($env:KAUEMODZ_LAUNCHER_SNAPSHOT); $enc.Save($fs); $fs.Close()
    $win.Close(); return
}
$null = $win.ShowDialog()
