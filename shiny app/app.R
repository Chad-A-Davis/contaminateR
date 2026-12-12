library(shiny)
library(bslib)
library(ggplot2)
source('R/generate_data.R')
source('R/fit_models.R')
source('R/sim_grid.R', local = TRUE)

methods <- c('naive','approxdist','nonlogistic','obsloglik')
labels <- c('Naive logistic regression','Approximate distribution','Nonlogistic','Observed likelihood')
short_labels <- setNames(c('Naive','Approx.\ndistribution','Nonlogistic','Observed\nlikelihood'), methods)
method_cols <- c(naive='#9AA5AB', approxdist='#176B70', nonlogistic='#E07A5F', obsloglik='#3D5A80')

plot_theme <- function() {
  theme_minimal(base_size = 14) +
    theme(panel.grid.minor = element_blank(),
          panel.grid.major = element_line(color = '#e3ebee'),
          axis.text = element_text(color = '#2b3a42'),
          axis.title = element_text(color = '#52616b', face = 'bold'),
          plot.background = element_rect(fill = NA, color = NA))
}
#### MY CHANGES
render_figure <- function(file, alt_text) {
  if (file.exists(file.path('www/figures', file))) {
    tags$img(src = paste0('figures/', file), class = 'result-figure', alt = alt_text)
  } else {
    div(class = 'figure-placeholder', p('Figure to be added'), tags$code(file))
  }
}

figure_slot <- function(files, heading, description) {
  content <- if (length(files) == 1 && is.null(names(files))) {
    render_figure(files, heading)
  } else {
    tabs <- Map(function(label, file) {
      tabPanel(label, render_figure(file, paste(heading, '-', label)))
    }, names(files), files)
    do.call(tabsetPanel, c(list(type = 'tabs'), unname(tabs)))
  }
  
  tags$section(
    class = 'report-section',
    h2(heading),
    content,
    p(class = 'interpretation', description)
  )
}
##############################################################################


ui <- navbarPage(
  title='SAMBA | Simulation study',
  theme=bs_theme(version=5, bootswatch='flatly', primary='#176B70'),
  fluid=TRUE,
  inverse=TRUE,
  header=tagList(withMathJax(), tags$head(
    tags$link(rel='stylesheet', href='https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=Space+Grotesk:wght@500;700&display=swap'),
    tags$style(HTML('
    body {overflow-y:auto; font-size:16px; line-height:1.65; font-family:Inter,system-ui,sans-serif; background:linear-gradient(180deg,#eef5f6 0%,#f8fafb 400px); color:#24323a;}
    h1,h2,h3,.navbar-brand {font-family:"Space Grotesk",Inter,sans-serif; letter-spacing:-0.01em;}

    /* Navbar */
    .navbar {background:linear-gradient(90deg,#0c2f35 0%,#176B70 100%) !important; box-shadow:0 4px 18px rgba(12,47,53,.25); border:none;}
    .navbar-brand {font-weight:700; color:#fff !important;}
    .navbar .nav-link {color:rgba(255,255,255,.75) !important; font-weight:500; border-bottom:3px solid transparent; transition:all .2s;}
    .navbar .nav-link:hover {color:#fff !important; border-bottom-color:rgba(255,255,255,.5);}
    .navbar .nav-link.active {color:#fff !important; border-bottom-color:#7fe0d4;}

    /* Layout */
    .report {max-width:1000px; margin:0 auto; padding:35px 20px 70px;}
    .simulation {max-width:1450px; margin:0 auto; padding:30px 20px 70px;}
    h1 {font-size:clamp(30px,4vw,46px); line-height:1.18; margin-bottom:20px; font-weight:700;}
    h2 {font-size:25px; margin:0 0 15px; font-weight:700; color:#0f4a50;} h3 {font-size:20px; margin:20px 0 10px; color:#176B70;}

    /* Hero */
    .hero {background:linear-gradient(135deg,#0c2f35 0%,#176B70 60%,#2aa198 100%); color:#fff; border-radius:20px; padding:42px 38px; margin-bottom:10px; box-shadow:0 14px 40px rgba(23,107,112,.35); position:relative; overflow:hidden;}
    .hero:after {content:""; position:absolute; right:-80px; top:-80px; width:280px; height:280px; border-radius:50%; background:rgba(255,255,255,.08);}
    .hero h1 {color:#fff; margin-bottom:14px;}
    .hero .eyebrow {color:#9cf0e4;}
    .hero .lead {color:rgba(255,255,255,.88); margin:0;}

    /* Cards */
    .report-section {margin:26px 0; padding:24px 28px; background:#fff; border-radius:16px; border-left:5px solid #176B70; box-shadow:0 4px 20px rgba(30,60,70,.08); transition:transform .2s, box-shadow .2s;}
    .report-section:hover {transform:translateY(-2px); box-shadow:0 10px 28px rgba(30,60,70,.13);}
    .eyebrow {letter-spacing:3px;color:#176B70;font-weight:700;font-size:12px;margin-bottom:8px;}
    .lead {font-size:19px;color:#52616b;}
    .note,.interpretation {color:#52616b;font-size:15px;}
    .figure-placeholder {min-height:280px;border:2px dashed #b9c7cd;border-radius:12px;background:#f8fafb;display:flex;flex-direction:column;align-items:center;justify-content:center;margin:15px 0;color:#7d8d95;}
    .result-figure {display:block;width:100%;height:auto;margin:20px auto;border-radius:12px;box-shadow:0 4px 16px rgba(0,0,0,.1);}

    /* Tables */
    .table-scroll {overflow-x:auto;width:100%;border-radius:10px;} .table {width:100%; margin-bottom:0;}
    .table thead th {background:#176B70; color:#fff; border:none; font-weight:600;}
    .table tbody tr {transition:background .15s;}
    .table tbody tr:hover {background:#e8f4f4;}
    .table td, .table th {padding:.55rem .8rem;}

    /* Simulation sidebar */
    .sim-settings {padding:22px 24px; background:#fff; border-radius:16px; box-shadow:0 4px 20px rgba(30,60,70,.1); border-top:5px solid #176B70; align-self:flex-start;}
    .sim-settings h3 {margin-top:0;}
    .btn-primary {background:linear-gradient(135deg,#176B70,#2aa198); border:none; border-radius:999px; padding:10px 26px; font-weight:600; box-shadow:0 4px 12px rgba(23,107,112,.35); transition:transform .15s, box-shadow .15s; width:100%; margin:8px 0 12px;}
    .btn-primary:hover {transform:translateY(-1px); box-shadow:0 8px 18px rgba(23,107,112,.45);}
    .btn-default {border-radius:999px; border:2px solid #176B70; color:#176B70; font-weight:600; margin-right:8px;}
    .btn-default:hover {background:#176B70; color:#fff;}
    .irs--shiny .irs-bar {background:#176B70; border-color:#176B70;}
    .irs--shiny .irs-handle {border-color:#176B70;}
    .irs--shiny .irs-single, .irs--shiny .irs-from, .irs--shiny .irs-to {background:#176B70;}
    .form-control, .form-select {border-radius:10px;}
    .run-summary {margin:20px 0; padding:14px 18px; background:#e6f4f3; border-radius:12px; color:#0f4a50; font-weight:500;}
    .run-summary p {margin:2px 0;}
    .shiny-plot-output {margin:15px 0;} dt {margin-top:12px; color:#0f4a50;} dd {margin-bottom:12px;}
    .report-section code {background:#eef3f5; padding:2px 8px; border-radius:6px;}
    a {color:#176B70; font-weight:600;}
    @media(max-width:767px){.sim-settings {padding-right:12px;margin-bottom:30px;} .hero {padding:28px 22px;} .report-section {padding:18px;}}
  ')))),
  tabPanel('Overview', div(class='report',
                           div(class='hero',
                               div(class='eyebrow','RESEARCH COMPANION'),
                               h1('Estimating disease associations under outcome misclassification'),
                               p(class='lead','How do correction methods perform when true disease status is imperfectly observed?')),
                           tags$section(class='report-section',h2('Research question'),p('Under perfect specificity and no selection bias, how do sample size, disease prevalence, false-negative rate, disease association strength and covariate effects on sensitivity affect estimation and inference for the true disease-model slope?')),
                           tags$section(class='report-section',h2('Data-generating mechanism'),
                                        h3('Disease mechanism'),p('Independent standard normal covariates X and Z.'),
                                        p('$$D_i \\mid Z_i \\sim \\mathrm{Bernoulli}(p_i),\\quad \\mathrm{logit}(p_i)=\\theta_0+\\theta_Z Z_i$$'),p('The target is the log odds ratio for a one-unit increase in Z.'),
                                        h3('Observation mechanism'),p('$$\\mathrm{logit}(c_i)=\\beta_0+\\beta_X X_i$$'),p('$$D_i^* \\mid D_i,X_i \\sim \\mathrm{Bernoulli}(D_i c_i)$$'),p('Perfect specificity: false negatives are possible, false positives are not.')),
                           tags$section(class='report-section',h2('Methods compared'),tags$dl(
                             tags$dt('Naive logistic regression'),tags$dd('Uncorrected regression of observed disease status on Z.'),
                             tags$dt('approxdist()'),tags$dd('SAMBA correction supplied with theoretical marginal sensitivity.'),
                             tags$dt('nonlogistic()'),tags$dd('SAMBA correction supplied with true individual sensitivity.'),
                             tags$dt('obsloglik()'),tags$dd('SAMBA observed likelihood with sensitivity intercept fixed at its true value.')),
                             p(class='note','These comparisons use oracle information about sensitivity.')),
                           tags$section(class='report-section',h2('Simulation design'),p('The full study comprises 243 conditions, 200 replications per condition, and four estimators.'),div(class='table-scroll',tableOutput('design')),p(class='note','Intercepts are calibrated to achieve the target marginal prevalence and sensitivity.'),
                                        h3('Evaluation criteria'),p('Relative bias, root mean squared error (RMSE), and 95% Wald interval coverage.'),tags$a(href='simulation_design.pdf',target='_blank','Read the full simulation design (PDF) \u2192')))),
  tabPanel('Interactive simulation',div(class='simulation',h1('Explore one simulation condition'),
                                        fluidRow(column(3,class='sim-settings',h3('Simulation settings'),
                                                        selectInput('n','Sample size (n)',n_levels,selected=1000),
                                                        sliderInput('pm','False-negative rate',.15,.60,.30,step=.05),
                                                        sliderInput('pr','Disease prevalence',.05,.30,.10,step=.05),
                                                        sliderInput('theta','Disease-model slope',.1,1,.5,step=.1),
                                                        sliderInput('beta','Sensitivity-model slope',.1,1,.5,step=.1),
                                                        numericInput('reps','Replications',10,min=1,max=50,step=1),
                                                        numericInput('seed','Random seed',777,min=1,max=1000000,step=1),
                                                        actionButton('go','\u25B6  Run simulation',class='btn-primary'),p(class='note','Up to 50 replications. Small runs are illustrative.')),
                                                 column(9,p(class='note','Choose settings, then run the simulation. Results update only when you click Run.'),uiOutput('run_info'),
                                                        tags$section(class='report-section',h2('First replication: disease classification'),div(class='table-scroll',tableOutput('classification'))),
                                                        tags$section(class='report-section',h2('First replication: estimates and 95% intervals'),plotOutput('intervals',height='380px')),
                                                        tags$section(class='report-section',h2('Monte Carlo performance'),div(class='table-scroll',tableOutput('performance')),p(class='note','Metrics use valid fits only and require at least two valid replications per method. Failed and invalid fits are counted separately.')),
                                                        tags$section(class='report-section',h2('Sampling distributions'),plotOutput('distribution',height='420px')),
                                                        tags$section(class='report-section',h2('Inspect generated data'),div(class='table-scroll',tableOutput('preview')),br(),downloadButton('data_download','Download first dataset'),downloadButton('fit_download','Download all fits')),
                                                        )))),
  tabPanel('Study results', div(class = 'report',
  div(class = 'hero',
    div(class = 'eyebrow', 'FULL STUDY'),
    h1('Full simulation results'),
    p(class = 'lead', 'Results of the 243-condition, 200-replication study.')
  ),
  figure_slot(
    c(
      'Overall'      = 'relative_bias_comprehensive_plot.png',
      'By beta_x'    = 'relative_bias_by_beta_x.png',
      'By n'         = 'relative_bias_by_n.png'
    ),
    'Relative bias',

    'The naive method always has the largest negative bias, and this gets pronounced at higher
theta_z’s. For the other methods, though, high theta_z leads to lower bias, especially for the
nonlogistic and obsloglik methods. Approxdist has more negative bias at larger values of p_r.'
  ),
  figure_slot(
    c(
      'Overall'      = 'rmse_comprehensive_plot.png',
      'By beta_x'    = 'rmse_by_beta_x.png',
      'By n'         = 'rmse_by_n.png'
    ),
    'Root mean squared error',
    'Larger values of theta_z lead to more variation in the results. Higher p_r’s lead to
lower RMSE’s overall, but higher RMSE’s on the naive method compared to the other methods.
Higher values of n also lead to smaller RMSE’s overall, and higher p_m’s raise the RMSE for
the naive method (especially on p_r=0.3). The nonlogistic and obsloglik methods have similar
performance no matter which setting.'
      
  ),
  figure_slot('upd_coverage_pm_by_pr.png', '95% interval coverage', 
              'Both nonlogistic and obsloglik maintain nominal 95% Wald interval coverage 
              across all prevalence (p_r) and false-negative (p_m) levels. At low 
              prevalence (p_r = 0.05), all four methods remain close to 95%, but as 
              prevalence increases to p_r = 0.3, attenuation bias drives severe 
              under-coverage for naive logistic regression (falling to ~61% at p_m = 0.6) 
              and moderate under-coverage for approxdist (dropping to ~89% at p_m = 0.6)'),
  tags$section(class = 'report-section', h2('Summary and implications'), 
               p('The nonlogistic and obsloglik perform nearly identically and deliver the 
                 most reliable inference. Across virtually all conditions, the two exact methods 
                 track each other closely. They eliminate attenuation bias (retaining only a 
                 slight positive finite-sample bias that shrinks near zero by n = 5000) and hold
                 nominal 95% Wald interval coverage across every prevalence and false-negative rate tested.
                 This makes them the safest default, especially when prevalence is moderate to high.'))
)))

server <- function(input, output, session) {
  output$design <- renderTable(data.frame(Factor=c('Sample size','False-negative rate','Prevalence','Disease slope','Sensitivity slope'),Levels=c('500, 1000, 5000','0.15, 0.30, 0.60','0.05, 0.10, 0.30','0.1, 0.5, 1','0.1, 0.5, 1')))
  result <- eventReactive(input$go, {
    validate(need(requireNamespace('SAMBA',quietly=TRUE),'Install the SAMBA package to run the simulation.'),need(is.finite(input$reps) && input$reps %in% 1:50,'Enter 1–50 whole replications.'),need(is.finite(input$seed) && input$seed %in% 1:1000000,'Enter a valid whole-number seed.'))
    s <- list(n=as.integer(input$n),pm=input$pm,pr=input$pr,theta=input$theta,beta=input$beta,reps=input$reps,seed=input$seed)
    t0 <- calibrate_intercept(s$pr,s$theta); b0 <- calibrate_intercept(1-s$pm,s$beta)
    first <- NULL
    fits <- withProgress(message='Generating data and fitting models',value=0,{
      rows <- lapply(seq_len(s$reps),function(i){
        set.seed(s$seed+i-1L)
        d <- generate_data(s$n,s$pm,s$pr,s$theta,s$beta,t0,b0)
        if(i==1L) first <<- d
        f <- fit_models(d,b0,1-s$pm); f$replication <- i; f$seed <- s$seed+i-1L
        incProgress(1/s$reps,detail=paste('Replication',i,'of',s$reps)); f
      }); do.call(rbind,rows)
    })
    fits$method <- factor(fits$method,levels=methods)
    list(settings=s,first=first,fits=fits,t0=t0,b0=b0)
  })
  output$run_info <- renderUI({r<-result(); s<-r$settings; div(class='run-summary',p(sprintf('Completed: n = %d | miss rate = %.2f | prevalence = %.2f | disease slope = %.2f | sensitivity slope = %.2f | R = %d | seed = %d',s$n,s$pm,s$pr,s$theta,s$beta,s$reps,s$seed)),p(sprintf('Calibrated intercepts: theta0 = %.3f; beta0 = %.3f',r$t0,r$b0)))})
  output$classification <- renderTable({d<-result()$first; data.frame(True=c('Absent','Present'),Observed_absent=c(sum(d$D==0 & d$Dstar==0),sum(d$D==1 & d$Dstar==0)),Observed_present=c(sum(d$D==0 & d$Dstar==1),sum(d$D==1 & d$Dstar==1)))})
  output$intervals <- renderPlot({
    r<-result(); f<-subset(r$fits,replication==1 & status=='ok'); validate(need(nrow(f)>0,'No valid first-replication fits.'))
    ggplot(f,aes(estimate,method,color=method))+
      geom_vline(xintercept=r$settings$theta,linetype=2,color='#176B70',linewidth=.8)+
      geom_segment(aes(x=estimate-1.96*se,xend=estimate+1.96*se,yend=method),linewidth=1.4,lineend='round',alpha=.8)+
      geom_point(size=4.5)+
      scale_color_manual(values=method_cols,guide='none')+
      scale_y_discrete(labels=short_labels)+
      labs(x='Estimated disease slope',y=NULL)+plot_theme()
  })
  output$performance <- renderTable({r<-result(); t<-r$settings$theta; do.call(rbind,lapply(methods,function(m){a<-subset(r$fits,method==m); f<-subset(a,status=='ok'); k<-nrow(f); use<-r$settings$reps>1 && k>1; data.frame(Method=m,Valid=k,Failed=nrow(a)-k,Relative_bias_pct=if(use)100*mean(f$estimate-t)/t else NA_real_,RMSE=if(use)sqrt(mean((f$estimate-t)^2)) else NA_real_,Coverage_pct=if(use)100*mean(abs(f$estimate-t)<=1.96*f$se) else NA_real_)}))},digits=3)
  output$distribution <- renderPlot({
    r<-result(); f<-subset(r$fits,status=='ok'); validate(need(r$settings$reps>1 && nrow(f)>0,'Run multiple replications to explore sampling distributions.'))
    ggplot(f,aes(method,estimate,fill=method,color=method))+
      geom_hline(yintercept=r$settings$theta,linetype=2,color='#176B70',linewidth=.8)+
      geom_boxplot(outlier.shape=NA,alpha=.25,color='#2b3a42',linewidth=.5)+
      geom_jitter(width=.12,alpha=.6,size=2)+
      scale_fill_manual(values=method_cols,guide='none')+
      scale_color_manual(values=method_cols,guide='none')+
      scale_x_discrete(labels=short_labels)+
      labs(x=NULL,y='Estimated disease slope')+plot_theme()
  })
  output$preview <- renderTable(head(result()$first,10),digits=3)
  output$diagnostics <- renderTable({f<-result()$fits; d<-f[f$status!='ok' | (!is.na(f$message)&nzchar(f$message)),c('replication','method','status','message')]; if(!nrow(d)) data.frame(Message='No diagnostics recorded by the supplied fitting function.') else head(d,50)})
  output$data_download <- downloadHandler(filename=function() 'generated_data.csv',content=function(file) write.csv(result()$first,file,row.names=FALSE))
  output$fit_download <- downloadHandler(filename=function() 'model_fits.csv',content=function(file){r<-result(); f<-r$fits; for(nm in names(r$settings)) if(nm!='seed') f[[nm]]<-r$settings[[nm]]; write.csv(f,file,row.names=FALSE)})
}
shinyApp(ui,server)
