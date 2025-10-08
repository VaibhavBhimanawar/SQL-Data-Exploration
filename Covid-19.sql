Select * 
from PortfolioProject..CovidDeaths$
order by 3,4
 
Select * 
from PortfolioProject..CovidDeaths$
where continent is not null
order by 3,4

Select * 
from PortfolioProject..CovidVaccinations$
order by 3,4 

 
Select location,date,total_cases,new_cases,total_deaths,population
from PortfolioProject..CovidDeaths$
where continent is not null
order by 1,2


--Looking at Total Cases vs Total Deaths
--Shows likelihood of dting if you contract covid in your country

Select location,date,total_cases,total_deaths,(total_deaths/total_cases)*100 as DeathPercentage
from PortfolioProject..CovidDeaths$
where location like '%India%'
and continent is not null
order by 1,2

--Looking at Total Cases vs Population

Select location,date,population,total_cases,(total_cases/population)*100 as PercentPopulationInfected
from PortfolioProject..CovidDeaths$
where location like '%India%'
order by 1,2

--Looking at the country with highest infection rate

Select location,population,MAX(total_cases)as HighestInfectionCount,MAX((total_cases/population))*100 as
PercentPopulationInfected
from PortfolioProject..CovidDeaths$
--where location like '%India%'
Group by location,population
order by PercentPopulationInfected desc

--Showing Countries with highest Death Count per populatioon

Select location,MAX(cast(total_deaths as int))as TotaDeathCount
from PortfolioProject..CovidDeaths$
--where location like '%India%'
where continent is not null
Group by location
order by TotaDeathCount desc

--Lets Break things down by continent

--Showing continents with highest death count per population

Select continent,MAX(cast(total_deaths as int))as TotaDeathCount
from PortfolioProject..CovidDeaths$
--where location like '%India%'
where continent is  not null
Group by continent
order by TotaDeathCount desc

--Global Numbers

Select date,SUM((new_cases))as Total_cases,SUM(cast(new_deaths as int)) as Total_deaths,SUM(cast(new_deaths as int))/SUM(new_cases)*100 as DeathPercentage
from PortfolioProject..CovidDeaths$
--where location like '%India%'
where continent is not null
Group by date
order by 1,2 

---Looking at Total Population vs Vaccinations
With Popvsvac (Continent,Location,date,Population,New_Vaccinations,RollingPeopleVaccinated)
as
(
Select dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,
SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.Location Order by dea.location,
dea.Date) as RollingPeopleVaccinated
--(RollingPeopleVaccinated/population)*100
From PortfolioProject..CovidDeaths$ dea
Join PortfolioProject..CovidVaccinations$ vac
	On dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
--order by 2,3
)
Select * ,(RollingPeopleVaccinated/Population)*100
From Popvsvac

--TEMP Table
DROP Table if exists #percentPopulationVaccinated
Create Table #percentPopulationVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_vaccinations numeric,
RollingPeopleVaccinated numeric)

Insert into #percentPopulationVaccinated
Select dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,
SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.Location Order by dea.location,
dea.Date) as RollingPeopleVaccinated
--(RollingPeopleVaccinated/population)*100
From PortfolioProject..CovidDeaths$ dea
Join PortfolioProject..CovidVaccinations$ vac
	On dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
--order by 2,3

Select * ,(RollingPeopleVaccinated/Population)*100
From #percentPopulationVaccinated


---Creating View to store data for later visualizations

Create View percentPopulationVaccinated as
Select dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,
SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.Location Order by dea.location,
dea.Date) as RollingPeopleVaccinated
--(RollingPeopleVaccinated/population)*100
From PortfolioProject..CovidDeaths$ dea
Join PortfolioProject..CovidVaccinations$ vac
	On dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
--order by 2,3

Select *
From percentPopulationVaccinated